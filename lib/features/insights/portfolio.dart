import '../v4/obligations.dart';
import 'package:drift/drift.dart'
    show BooleanExpressionOperators, ComparableExpr;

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
  final start = DateTime(DateTime.now().year, DateTime.now().month - 5);
  return db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.standardRecords,
          db.creditCards,
          db.loans,
          db.paymentHistory,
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
            suggestions: (await db.customSelect(
              "SELECT count(*) AS n FROM standard_records WHERE kind='hint4' AND status='review'"
            ).getSingle()).read<int>('n'),
            plans:
                await (db.select(db.standardRecords)..where(
                      (r) =>
                          r.kind.isIn([
                            'window',
                            'reserve',
                            'income',
                            'recurring',
                            'monthly4',
                            'quarterly4',
                            'annual4',
                            'cleared4',
                            'replaces4',
                            'dismissedMissing4',
                          ]) &
                          r.status.equals('active'),
                    ))
                    .get(),
            cards: await db.select(db.creditCards).get(),
            loans: await db.select(db.loans).get(),
            instalments:
                await (db.select(db.paymentHistory)..where(
                      (t) => t.entityType.equals('loan') & t.isReverted.not(),
                    ))
                    .get(),
            cardPayments:await (db.select(db.paymentHistory)..where(
              (h)=>h.entityType.equals('card') & h.isReverted.not())).get(),
            banks: await db.select(db.bankAccounts).get(),
            rows: await (db.select(
              db.cardTransactions,
            )..where((t) => t.txDate.isBiggerOrEqualValue(start))).get(),
            cycles:
                await (db.select(db.cardBillingCycles)..where(
                      (t) =>
                          t.statementDate.isBiggerOrEqualValue(start) |
                          t.needsReview,
                    ))
                    .get(),
            statements: await (db.select(
              db.statements,
            )..where((t) => t.statementDate.isBiggerOrEqualValue(start))).get(),
          ),
        ),
      );
});

typedef Obligation = ({
  DateTime date,
  int amount,
  CreditCardEntry? card,
  LoanEntry? loan,
  StandardRow? plan,
});
typedef Limit = ({CreditCardEntry card, int used, int limit, bool estimated});
typedef Period = ({DateTime month, int spend, int billed});
typedef MissingBill = ({
  String key,
  String label,
  String category,
  DateTime expectedDate,
  DateTime? lastSeen,
  int? estimatedPaise,
  String source,
  int? cardId,
});

/// All aggregates use INR paise. Foreign purchases require the posted INR amount.
class Portfolio {
  Portfolio({
    required DateTime today,
    this.suggestions=0,
    this.plans = const [],
    this.cards = const [],
    this.banks = const [],
    List<LoanEntry> loans = const [],
    List<PaymentHistoryEntry> instalments = const [],
    List<PaymentHistoryEntry>? cardPayments,
    List<CardTransactionEntry> rows = const [],
    List<BillingEntry> cycles = const [],
    List<StatementEntry> statements = const [],
  }) : today = BillingCycleUtils.dayOnly(today) {
    final day = this.today;
    days = (plans.where((p) => p.kind == 'window').firstOrNull?.paise ?? 30)
        .clamp(1, 366);
    final end = DateTime(day.year, day.month, day.day + days);
    reserve = plans
        .where((p) => p.kind == 'reserve')
        .fold(0, (n, p) => n + (p.paise ?? 0));
    final cleared=plans.where((p)=>p.kind=='cleared4').map((p)=>p.token).toSet();
    final dismissedMissing = plans
        .where((p) => p.kind == 'dismissedMissing4')
        .map((p) => p.token)
        .toSet();
    for (final plan in plans) {
      final at = BillingCycleUtils.dayOnly(plan.at);
      if (at.isAfter(end)) continue;
      if (plan.kind == 'income' && !at.isBefore(day)) {
        income.add(plan);
      }
      if (plan.kind == 'monthly4' ||
          plan.kind == 'quarterly4' ||
          plan.kind == 'annual4') {
        final every = plan.kind == 'quarterly4'
            ? 3
            : plan.kind == 'annual4'
                ? 12
                : 1;
        final rule = RepeatRule(plan.token, at, every);
        for (final item in rule.between(at, end)) {
          if (cleared.contains(item.id)) continue;
          final d = item.due;
          events.add((
            date: DateTime(d.year, d.month, d.day),
            amount: plan.paise!,
            card: null,
            loan: null,
            plan: plan,
          ));
          // Flag missing utility/subscription/insurance/plan bill when an
          // occurrence is past grace (3 days) without being cleared.
          final dueLocal = DateTime(d.year, d.month, d.day);
          final mKey = 'plan/${plan.token}/${d.year}/${d.month}';
          if (!dismissedMissing.contains(mKey) &&
              day.difference(dueLocal).inDays >= 3 &&
              !dueLocal.isBefore(day.subtract(const Duration(days: 45)))) {
            missingBills.add((
              key: mKey,
              label: plan.payload,
              category: plan.status == 'active' ? 'Recurring bill' : plan.status,
              expectedDate: dueLocal,
              lastSeen: at,
              estimatedPaise: plan.paise,
              source: 'Confirmed schedule',
              cardId: null,
            ));
          }
        }
      }
      if (plan.kind == 'recurring' && !cleared.contains('single/${plan.token}')) {
        events.add((
          date: at,
          amount: plan.paise!,
          card: null,
          loan: null,
          plan: plan,
        ));
      }
    }
    final byCard = {for (final c in cards) c.id: c};
    final spending = <int, int>{},
        billing = <(int, int), int>{},
        open = <int, int>{};
    final start = DateTime(day.year, day.month - 5);
    cash = banks
        .where((b) => b.balanceKnown != false)
        .fold<int>(0, (v, b) => v + Money.paise(b.currentBalance));
    final tomorrow = DateTime(day.year, day.month, day.day + 1);
    final cutoffs = <int, DateTime>{};
    for (final c in cards) {
      final d =
          c.activeStatementDate ??
          BillingCycleUtils.lastStatementDate(c.statementDay, day);
      cutoffs[c.id] = DateTime(d.year, d.month, d.day + 1);
    }
    final feeCache = <String, bool>{};
    for (final row in rows) {
      final card = byCard[row.cardId];
      if (card == null || !row.txDate.isBefore(tomorrow)) {
        continue;
      }
      final value = Money.paise(row.amount), month = Money.month(row.txDate);
      if (row.statementId == null && !row.txDate.isBefore(cutoffs[card.id]!)) {
        open[card.id] = (open[card.id] ?? 0) + (row.isCredit ? -value : value);
      }
      if (row.txDate.isBefore(start) || row.isCredit || value <= 0) continue;
      if (feeCache.putIfAbsent(
            row.merchant,
            () => StatementTextUtils.matchFeeReason(row.merchant) != null,
          ) ||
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
    final postings=<int,List<PaymentHistoryEntry>>{};
    final usedDebits=<int,int>{};
    for(final h in cardPayments??const <PaymentHistoryEntry>[]) {
      if(h.entityType!='card'||h.isReverted)continue;
      (postings[h.entityId]??=[]).add(h);
      final debit=h.bankTxId;
      if(debit!=null) {
        final owner=usedDebits.putIfAbsent(debit,()=>h.entityId);
        if(owner!=h.entityId)review.addAll([owner,h.entityId]);
      }
    }
    for (final card in cards) {
      final cardStmts = statements.where((s) => s.cardId == card.id).toList()
        ..sort((a, b) => a.statementDate.compareTo(b.statementDate));
      final expected = missingStatement(
        cardStmts.map((s) => s.statementDate),
        day,
      );
      final cKey = expected == null
          ? ''
          : 'card/${card.id}/${expected.year}/${expected.month}';
      if (expected != null &&
          !dismissedMissing.contains(cKey) &&
          (card.billSource == 'none' ||
              card.activeStatementDate == null ||
              civil(card.activeStatementDate!)
                  .isBefore(expected.subtract(const Duration(days: 4))))) {
        final expLocal = DateTime(expected.year, expected.month, expected.day);
        missing[card.id] = expLocal;
        missingBills.add((
          key: cKey,
          label: '${card.bankName} ${card.cardName}',
          category: 'Card statement',
          expectedDate: expLocal,
          lastSeen: cardStmts.lastOrNull?.statementDate,
          estimatedPaise: null,
          source: '3+ statement history',
          cardId: card.id,
        ));
      }
      final state = BillingCycleUtils.resolveCardCycle(card, now: day);
      final amount = Money.paise(state.remainingDue);
      // Reconcile the stored projection with explicit cycle allocations.
      // A discrepancy is a review request, never a silent ledger mutation.
      if(cardPayments!=null && card.activeStatementDate!=null && card.totalDue>0) {
        final key='card/${card.id}/${civil(card.activeStatementDate!).millisecondsSinceEpoch}';
        final bills=[ObligationV4(key,'card/${card.id}',state.dueDate,
          Money.paise(card.totalDue),minimum:Money.paise(card.minDue))];
        final eventsForCycle=<Posting>[];
        for(final h in postings[card.id]??const <PaymentHistoryEntry>[]) {
          final cycle=h.cycleAt;
          if(cycle==null) {
            if (!civil(h.paidAt).isBefore(civil(card.activeStatementDate!))) {
              review.add(card.id);
            }
            continue;
          }
          if(civil(cycle)!=civil(card.activeStatementDate!))continue;
          eventsForCycle.add(Posting('payment/${h.id}',key,h.paidAt,
              Money.paise(h.amount),Proof.confirmed,debitId:h.bankTxId?.toString()));
        }
        try {
          final replay=projectBills(bills,eventsForCycle,today);
          if (payable(bills, replay) != amount ||
              replay[key]!.paid != Money.paise(card.paidAmount)) {
            review.add(card.id);
          }
        } on FormatException {
          review.add(card.id);
        } on StateError {
          review.add(card.id);
        }
      }
      if (card.totalDue > 0) {
        billing[(card.id, Money.month(state.statementDate))] = Money.paise(
          card.totalDue,
        );
      }
      if (amount > 0 && !state.dueDate.isAfter(end)) {
        events.add((
          date: state.dueDate,
          amount: amount,
          card: card,
          loan: null,
          plan: null,
        ));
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
      final first = l.firstTrackedMonth ?? day;
      final tracked = (first.year - day.year) * 12 + first.month - day.month;
      final recorded = <int, int>{};
      for (final h in instalments.where((h) => h.entityId == l.id)) {
        recorded.update(
          Money.month(h.cycleAt ?? h.paidAt),
          (n) => n + Money.paise(h.amount),
          ifAbsent: () => Money.paise(h.amount),
        );
      }
      for (int i = tracked.clamp(-600, 0); i <= 13 && count > 0; i++) {
        final date = BillingCycleUtils.clampDay(
          day.year,
          day.month + i,
          l.emiDay,
        );
        if (date.isAfter(end)) break;
        if (i == 0 && paid || l.paidMonth == Money.month(date)) continue;
        final remaining = amount - (recorded[Money.month(date)] ?? 0);
        if (remaining <= 0) continue;
        count--;
        events.add((
          date: date,
          amount: remaining,
          loan: l,
          card: null,
          plan: null,
        ));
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
    due = events.fold(0, (v, e) => v + e.amount);
    var balance = cash - reserve, index = 0, received = 0;
    for (int i = 0; i <= days; i++) {
      final date = DateTime(day.year, day.month, day.day + i);
      while (index < events.length && !events[index].date.isAfter(date)) {
        final e = events[index++];
        balance -= e.amount;
        if (balance < 0) {
          firstGap ??= e;
        }
      }
      runway.add(balance);
      received += income
          .where((p) => BillingCycleUtils.dayOnly(p.at) == date)
          .fold<int>(0, (a, p) => a + p.paise!);
      scenario.add(balance + received);
    }
  }
  final List<StandardRow> plans;
  final scenario = <int>[];
  late final int days, reserve;
  final income = <StandardRow>[];
  Obligation? firstGap;
  int? funding(Obligation e) =>
      e.card?.fundingBankId ??
      e.loan?.linkedBankAccountId ??
      int.tryParse(e.plan?.owner ?? '');
  String label(Obligation e) =>
      e.card?.cardName ?? e.loan?.loanName ?? e.plan!.payload;
  Map<int, (Obligation, int)> gaps({Map<int, int> simulation = const {}}) {
    final funds = {
      for (final b in banks)
        if (b.balanceKnown != false)
          b.id: Money.paise(b.currentBalance) + (simulation[b.id] ?? 0),
    };
    final gaps = <int, (Obligation, int)>{};
    for (final e in events) {
      final id = funding(e);
      if (id == null || !funds.containsKey(id)) continue;
      final left = funds[id]! - e.amount;
      funds[id] = left;
      if (left < 0) {
        gaps.putIfAbsent(id, () => (e, -left));
      }
    }
    return gaps;
  }

  final int suggestions;
  final missing=<int, DateTime>{};
  final missingBills = <MissingBill>[];
  final DateTime today;
  final List<CreditCardEntry> cards;
  final List<BankAccountEntry> banks;
  int due = 0, cash = 0, blocked = 0, capacity = 0, unbilled = 0;
  int? get buffer => banks.isEmpty || banks.any((b) => b.balanceKnown == false)
      ? null
      : runway.reduce(math.min);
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
