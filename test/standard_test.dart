import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';

import 'package:folio/features/insights/portfolio.dart';
import 'package:folio/core/utils/due_date_utils.dart';

void main() {
  late AppDatabase db;
  late FolioRepository repo;
  final today = BillingCycleUtils.dayOnly(DateTime.now());
  final cycle = BillingCycleUtils.compute(
    statementDay: 20,
    dueDay: 7,
    now: today,
  );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FolioRepository(db: db, notifications: NotificationService());
  });
  tearDown(() => db.close());

  Future<int> addCard() => db
      .into(db.creditCards)
      .insert(
        CreditCardsCompanion.insert(
          bankName: 'HDFC',
          cardName: 'Synthetic',
          last4: '4821',
          statementDay: 20,
          dueDay: 7,
          totalDue: const Value(5000),
          minDue: const Value(250),
          activeStatementDate: Value(cycle.lastStatementDate),
          activeDueDate: Value(cycle.activeCycleDueDate),
          billSource: const Value('pdf'),
        ),
      );

  test('03 distinct references survive same-day replay', () async {
    final id = await addCard();
    for (final key in ['A12345678', 'B12345678', 'A12345678', 'B12345678']) {
      await repo.recordCardPaymentFromSms(
        card: (await repo.getCardById(id))!,
        amount: 1000,
        paidAt: today,
        referenceId: key,
        sourceSmsKey: key,
        remindersEnabled: false,
      );
    }
    expect((await repo.getCardById(id))!.paidAmount, 2000);
  });
  test('13 missing collections cannot erase an existing vault', () async {
    final id = await addCard();
    final data = await repo.exportSnapshot();
    data.remove('creditCards');
    await expectLater(
      repo.importSnapshot(data, remindersEnabled: false),
      throwsFormatException,
    );
    expect(await repo.getCardById(id), isNotNull);
  });
  test('08 balance edit has one matching adjustment', () async {
    Future<int> save(double amount, [int? id]) => repo.saveBankAccount(
      id: id,
      bankName: 'Test',
      accountNickname: 'Demo',
      accountType: 'Savings',
      last4: '0001',
      currentBalance: amount,
      skinId: 'test',
    );
    final id = await save(9000);
    await save(8750, id);
    expect((await db.select(db.bankTransactions).getSingle()).amount, 250);
  });

  test('01 a paid December EMI stays closed but January is in range', () async {
    final now = DateTime(2030, 12, 29);
    await db
        .into(db.bankAccounts)
        .insert(
          BankAccountsCompanion.insert(
            bankName: 'Demo',
            accountNickname: 'Test',
            last4: '0001',
            currentBalance: const Value(10000),
          ),
        );
    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'Test',
            cardName: 'Test',
            last4: '0002',
            statementDay: 10,
            dueDay: 31,
            activeStatementDate: Value(DateTime(2030, 12, 10)),
            activeDueDate: Value(DateTime(2030, 12, 31)),
            totalDue: const Value(8000),
          ),
        );
    await db
        .into(db.loans)
        .insert(
          LoansCompanion.insert(
            lenderName: 'Test',
            loanName: 'Test',
            emiDay: 2,
            totalEmis: 6,
            emiAmount: const Value(5000),
            isPaidThisMonth: const Value(true),
            paidMonth: const Value(203012),
          ),
        );
    final p = Portfolio(
      today: now,
      banks: await db.select(db.bankAccounts).get(),
      cards: await db.select(db.creditCards).get(),
      loans: await db.select(db.loans).get(),
    );
    expect(p.buffer, -300000);
    expect(p.runway[4], -300000);
    expect(p.events.length, 2);
  });
  test('09 paid instalment reminders reach across New Year', () {
    final now = DateTime(2030, 12, 2);
    final slots = DueDateUtils.buildReminderSlotsForDate(
      dueDate: DueDateUtils.emiDate(2, paid: true, now: now),
      now: now,
    );
    expect(slots.map((s) => s.scheduledAt.day), [28, 31, 2]);
  });
}
