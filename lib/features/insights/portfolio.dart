import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/money.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../cards/domain/billing_cycle_utils.dart';
import '../statements/parser/statement_text_utils.dart';

/// One consistent read across cards, loans, cash and both bill sources.
final portfolioProvider = StreamProvider<Portfolio>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.creditCards,
          db.loans,
          db.bankAccounts,
          db.cardTransactions,
          db.cardBillingCycles,
          db.statements,
        },
      )
      .watch()
      .asyncMap(
        (_) => db.transaction(
          () async => Portfolio(
            today: DateTime.now(),
            cards: await db.select(db.creditCards).get(),
            loans: await db.select(db.loans).get(),
            banks: await db.select(db.bankAccounts).get(),
            rows: await db.select(db.cardTransactions).get(),
            cycles: await db.select(db.cardBillingCycles).get(),
            statements: await db.select(db.statements).get(),
          ),
        ),
      );
});

typedef Obligation = ({
  DateTime date,
  int amount,
  CreditCardEntry? card,
  LoanEntry? loan,
});
typedef Limit = ({CreditCardEntry card, int used, int limit, bool estimated});
typedef Period = ({DateTime month, int spend, int billed});

/// All aggregates use INR paise. Foreign purchases require the posted INR amount.
class Portfolio {
  Portfolio({
    required DateTime today,
    this.cards = const [],
    this.banks = const [],
    List<LoanEntry> loans = const [],
    List<CardTransactionEntry> rows = const [],
    List<BillingEntry> cycles = const [],
    List<StatementEntry> statements = const [],
  }) : today = BillingCycleUtils.dayOnly(today) {
    final day = this.today;
    final end = DateTime(day.year, day.month, day.day + 30);
    final byCard = {for (final c in cards) c.id: c};
    final spending = <int, int>{},
        billing = <(int, int), int>{},
        open = <int, int>{};
    final start = DateTime(day.year, day.month - 5);
    cash = banks.fold<int>(0, (v, b) => v + Money.paise(b.currentBalance));
    for (final row in rows) {
      final card = byCard[row.cardId];
      if (card == null || BillingCycleUtils.dayOnly(row.txDate).isAfter(day)) {
        continue;
      }
      final value = Money.paise(row.amount), month = Money.month(row.txDate);
      if (row.statementId == null &&
          BillingCycleUtils.isUnbilledSpendDate(card, row.txDate, now: day)) {
        open[card.id] = (open[card.id] ?? 0) + (row.isCredit ? -value : value);
      }
      if (row.txDate.isBefore(start) || row.isCredit || value <= 0) continue;
      if (StatementTextUtils.matchFeeReason(row.merchant) != null ||
          row.isFlaggedFee) {
        fees.add(row);
      }
      spending[month] = (spending[month] ?? 0) + value;
      categories[row.category] = (categories[row.category] ?? 0) + value;
      transactions.add(row);
    }
    open.updateAll((_, v) => math.max(0, v));
    unbilled = open.values.fold(0, (s, v) => s + v);
    transactions.sort((a, b) => b.txDate.compareTo(a.txDate));
    fees.sort((a, b) => b.txDate.compareTo(a.txDate));
    for (final s in [...statements]..sort((a, b) => a.id.compareTo(b.id))) {
      billing[(s.cardId, Money.month(s.statementDate))] = Money.paise(
        s.totalDue,
      );
    }
    for (final cycle in cycles) {
      billing[(cycle.cardId, Money.month(cycle.statementDate))] =
          cycle.billedPaise;
      if (cycle.needsReview) review.add(cycle.cardId);
    }
    for (final card in cards) {
      final state = BillingCycleUtils.resolveCardCycle(card, now: day);
      final amount = Money.paise(state.remainingDue);
      if (card.totalDue > 0) {
        billing[(card.id, Money.month(state.statementDate))] = Money.paise(
          card.totalDue,
        );
      }
      if (amount > 0) {
        events.add((
          date: state.dueDate,
          amount: amount,
          card: card,
          loan: null,
        ));
        due += amount;
      }
      final limit = Money.paise(card.creditLimit);
      if (limit > 0) {
        final used = card.availableLimit == null
            ? amount + (open[card.id] ?? 0)
            : math.max(0, limit - Money.paise(card.availableLimit!));
        limits.add((
          card: card,
          limit: limit,
          used: used,
          estimated: card.availableLimit == null,
        ));
        blocked += used;
        capacity += limit;
      }
    }
    for (final l in loans) {
      final paid =
          l.isPaidThisMonth &&
          (l.paidMonth == null || l.paidMonth == Money.month(day));
      var count = l.totalEmis - l.paidEmis;
      final amount = Money.paise(l.emiAmount);
      if (amount <= 0) continue;
      for (int i = paid ? 1 : 0; i <= 2 && count > 0; i++, count--) {
        final date = BillingCycleUtils.clampDay(
          day.year,
          day.month + i,
          l.emiDay,
        );
        if (date.isAfter(end) && i > 0) break;
        events.add((date: date, amount: amount, loan: l, card: null));
        if (i == 0) due += amount;
      }
    }
    events.sort((a, b) => a.date.compareTo(b.date));
    for (int i = 0; i < 6; i++) {
      final month = DateTime(start.year, start.month + i);
      final key = Money.month(month);
      periods.add((
        month: month,
        spend: spending[key] ?? 0,
        billed: billing.entries
            .where((e) => e.key.$2 == key)
            .fold<int>(0, (v, e) => v + e.value),
      ));
    }
    var balance = cash, index = 0;
    for (int i = 0; i <= 30; i++) {
      final date = DateTime(day.year, day.month, day.day + i);
      while (index < events.length && !events[index].date.isAfter(date)) {
        balance -= events[index++].amount;
      }
      runway.add(balance);
    }
  }
  final DateTime today;
  final List<CreditCardEntry> cards;
  final List<BankAccountEntry> banks;
  int due = 0, cash = 0, blocked = 0, capacity = 0, unbilled = 0;
  int? get buffer => banks.isEmpty ? null : cash - due;
  double? get utilization => capacity == 0 ? null : blocked / capacity;
  final review = <int>{};
  final events = <Obligation>[];
  final limits = <Limit>[];
  final periods = <Period>[];
  final runway = <int>[];
  final transactions = <CardTransactionEntry>[],
      fees = <CardTransactionEntry>[];
  final categories = <String, int>{};
}
