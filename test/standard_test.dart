import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/standard/ledger.dart';
import 'package:folio/features/sms/domain/discovery.dart';
import 'package:folio/core/services/platform_channel_service.dart';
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
      plans: [
        StandardRow(
          kind: 'window',
          token: 'days',
          owner: '',
          at: now,
          paise: 14,
          status: 'active',
          payload: '{}',
        ),
      ],
      banks: await db.select(db.bankAccounts).get(),
      cards: await db.select(db.creditCards).get(),
      loans: await db.select(db.loans).get(),
    );
    expect(p.days, 14);
    expect(p.runway.length, 15);
    expect(p.firstGap!.date, DateTime(2031, 1, 2));
    expect(p.firstGap!.loan, isNotNull);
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

  Future<int> bank(double n, String tail) => repo.saveBankAccount(
    bankName: 'HDFC',
    accountNickname: 'Synthetic',
    accountType: 'Savings',
    last4: tail,
    currentBalance: n,
    skinId: 'test',
  );
  test('02 second assigned debit shows the gap in one account', () async {
    final id = await bank(6000, '0001');
    await bank(100000, '0002');
    for (final d in [1, 2]) {
      await db
          .into(db.standardRecords)
          .insert(
            StandardRecordsCompanion.insert(
              kind: 'recurring',
              token: '$d',
              owner: Value('$id'),
              at: DateTime(2031, 1, d),
              paise: const Value(400000),
              payload: const Value('Example'),
            ),
          );
    }
    final p = Portfolio(
      today: DateTime(2030, 12, 29),
      banks: await db.select(db.bankAccounts).get(),
      plans: await db.select(db.standardRecords).get(),
    );
    expect(p.buffer, greaterThan(0));
    expect(p.gaps()[id]!.$2, 200000);
    expect(p.gaps()[id]!.$1.date, DateTime(2031, 1, 2));
  });
  for (final bankFirst in [true, false]) {
    test(
      '04 one issuer settlement across scans, bank first $bankFirst',
      () async {
        final b = await bank(15000, '0001'), c = await addCard();
        final at = DateTime.now().add(const Duration(seconds: 10));
        Future<void> debit() async {
          await repo.applyBankSmsUpdate(
            accountId: b,
            txDate: at,
            amount: 1000,
            direction: 'debit',
            counterparty: 'Card payment',
            paymentMode: 'UPI',
            referenceId: 'ABC00000042',
          );
        }

        if (bankFirst) await debit();
        await repo.recordCardPaymentFromSms(
          card: (await repo.getCardById(c))!,
          amount: 1000,
          paidAt: at,
          referenceId: 'ABC00000042',
          sourceSmsKey: 'fixture',
          remindersEnabled: false,
        );
        if (!bankFirst) await debit();
        final payment = await db.select(db.paymentHistory).getSingle();
        expect(
          payment.bankTxId,
          (await db.select(db.bankTransactions).getSingle()).id,
        );
        expect(Breakdown(await Ledger(db).page()).gross, 0);
        await repo.revertCardPayment(payment.id, remindersEnabled: false);
        expect(
          (await db.select(db.bankAccounts).getSingle()).currentBalance,
          14000,
        );
        expect((await db.select(db.bankTransactions).get()).length, 1);
      },
    );
  }
  test('05 internal transfer does not inflate income or spending', () async {
    final a = await bank(6000, '0001'), b = await bank(10000, '0002');
    await repo.transfer(a, b, 5000);
    final stats = Breakdown(await Ledger(db).page());
    expect(stats.gross, 0);
    expect(stats.income, 0);
  });
  test('07 undo only the selected payment once', () async {
    final b = await bank(10000, '0001'), c = await addCard();
    for (final n in [2000.0, 3000.0]) {
      await repo.recordPayment(
        (await repo.getCardById(c))!,
        amount: n,
        bankId: b,
        remindersEnabled: false,
      );
    }
    final row = (await db.select(db.paymentHistory).get()).firstWhere(
      (p) => p.amount == 3000,
    );
    for (int i = 0; i < 2; i++) {
      await repo.revertCardPayment(row.id, remindersEnabled: false);
    }
    expect((await repo.getCardById(c))!.paidAmount, 2000);
    expect((await db.select(db.bankAccounts).getSingle()).currentBalance, 8000);
  });
  test(
    '08 stale nickname edit preserves SMS, late history is separate',
    () async {
      final id = await bank(9000, '0001');
      final time = DateTime.now().add(const Duration(minutes: 5));
      await repo.applyBankSmsUpdate(
        accountId: id,
        txDate: time,
        amount: 250,
        direction: 'debit',
        counterparty: 'Test',
        paymentMode: 'UPI',
        balanceAfter: 8750,
      );
      await repo.saveBankAccount(
        id: id,
        originalBalance: 9000,
        currentBalance: 9000,
        bankName: 'HDFC',
        accountNickname: 'New',
        accountType: 'Savings',
        last4: '0001',
        skinId: 'test',
      );
      await repo.applyBankSmsUpdate(
        accountId: id,
        txDate: today,
        amount: 10,
        direction: 'debit',
        counterparty: 'Earlier',
        paymentMode: 'UPI',
      );
      expect(
        (await db.select(db.bankAccounts).getSingle()).currentBalance,
        8750,
      );
      expect((await db.select(db.bankTransactions).get()).length, 2);
    },
  );
  test('10 pause, restart and replay 3151 synthetic messages with tied timestamps', () async {
    final service = Discovery(db, repo);
    Future<List<RawSmsEnvelope>> read({
      required int lastDateMs,
      required int lastId,
    }) async => [
      for (int n = lastId + 1; n <= 3151 && n <= lastId + 250; n++)
        RawSmsEnvelope(
          id: n,
          dateMs: today.millisecondsSinceEpoch,
          sender: 'VM-HDFCBK',
          body: n % 100 == 0
              ? 'Sent Rs.5,000.00 From HDFC Bank A/c *1111 To SELF On 23/12/26 Ref ${500000000000 + n}'
              : 'OTP for synthetic data only',
        ),
    ];
    final partial = await service.scan(
      read: read,
      allowed: () async => true,
      since: 0,
      maxPages: 5,
    );
    expect(partial.complete, isFalse);
    expect(partial.scanned, 1250);
    final done = await Discovery(
      db,
      repo,
    ).scan(read: read, allowed: () async => true, since: 0);
    expect(done.scanned, 1901);
    expect(done.complete, isTrue);
    await service.scan(
      read: read,
      allowed: () async => true,
      since: 0,
      restart: true,
    );
    final records = await (db.select(
      db.standardRecords,
    )..where((r) => r.kind.equals('evidence'))).get();
    expect(records.length, 31);
    expect(
      records.every(
        (r) =>
            !r.payload.contains('Sent Rs') && !r.payload.contains('500000000'),
      ),
      isTrue,
    );
  });

  test('08 late delta, tied deltas and intermediate snapshot settle in either order', () async {
    final start = today.add(const Duration(days: 1));
    for (final order in [
      [3, 1, 2, 4],
      [2, 4, 1, 3],
    ]) {
      final id = await bank(9000, order.first == 3 ? '0001' : '0002');
      for (final n in order) {
        await repo.applyBankSmsUpdate(
          accountId: id,
          txDate: start.add(Duration(minutes: n == 4 ? 3 : n)),
          amount: 100,
          direction: 'debit',
          counterparty: 'Synthetic',
          paymentMode: 'UPI',
          referenceId: 'demoRef$n',
          balanceAfter: n == 2 ? 8500 : null,
        );
      }
      expect(
        (await (db.select(
          db.bankAccounts,
        )..where((b) => b.id.equals(id))).getSingle()).currentBalance,
        8300,
      );
    }
  });
  test('04 unrelated same-amount rows are not settlements', () async {
    final b = await bank(8000, '0001'), c = await addCard();
    final at = DateTime.now().add(const Duration(minutes: 1));
    await repo.applyBankSmsUpdate(
      accountId: b,
      txDate: at,
      amount: 1000,
      direction: 'debit',
      counterparty: 'Synthetic Cafe',
      paymentMode: 'UPI',
      referenceId: 'ABC00000042',
    );
    await repo.recordCardPaymentFromSms(
      card: (await repo.getCardById(c))!,
      amount: 1000,
      paidAt: at,
      referenceId: 'ABC00000043',
      sourceSmsKey: 'demo',
      remindersEnabled: false,
    );
    expect((await db.select(db.paymentHistory).getSingle()).bankTxId, isNull);
    expect(Breakdown(await Ledger(db).page()).gross, 100000);
  });

  test(
    '06 category writes share a stable identity across restore and net refunds',
    () async {
      final c = await addCard();
      final s = await db
          .into(db.statements)
          .insert(
            StatementsCompanion.insert(
              cardId: c,
              billingMonth: '2030-01',
              statementDate: today,
              dueDate: today.add(const Duration(days: 15)),
            ),
          );
      for (final name in ['Demo Cafe', 'Demo Studio']) {
        final id = await db
            .into(db.cardTransactions)
            .insert(
              CardTransactionsCompanion.insert(
                cardId: c,
                statementId: Value(s),
                txDate: today,
                merchant: name,
                amount: 500,
              ),
            );
        await db
            .into(db.statementTransactions)
            .insert(
              StatementTransactionsCompanion.insert(
                statementId: s,
                cardId: c,
                ledgerId: Value(id),
                txDate: today,
                merchant: name,
                amount: 500,
              ),
            );
      }
      final target = (await db.select(db.statementTransactions).get()).last;
      await repo.updateTransactionCategory(target.id, 'Books');
      final data = await repo.exportSnapshot();
      await repo.importSnapshot(data, remindersEnabled: false);
      final restored = await Ledger(db).page(term: 'Books');
      expect(restored.single.name, 'Demo Studio');
      expect(
        (await db.select(db.statementTransactions).get()).last.category,
        'Books',
      );
      final other = await db
          .into(db.cardTransactions)
          .insert(
            CardTransactionsCompanion.insert(
              cardId: c,
              txDate: today,
              merchant: 'Synthetic order',
              amount: 900,
            ),
          );
      await db
          .into(db.cardTransactions)
          .insert(
            CardTransactionsCompanion.insert(
              cardId: c,
              txDate: today,
              merchant: 'Synthetic order refund',
              amount: 200,
              isCredit: const Value(true),
            ),
          );
      expect(other, greaterThan(0));
      expect(
        Breakdown(await Ledger(db).page(term: 'Synthetic order')).net,
        70000,
      );
    },
  );

  test('04 automatic settlement requires explicit consent, exact references and a funded card', () async {
    final b = await bank(9000, '0001'), c = await addCard();
    final t = DateTime.now();
    await (db.update(db.bankAccounts)..where((r) => r.id.equals(b))).write(
      BankAccountsCompanion(
        balanceUpdatedAt: Value(t.subtract(const Duration(minutes: 1))),
      ),
    );
    await (db.update(db.creditCards)..where((r) => r.id.equals(c))).write(
      CreditCardsCompanion(
        fundingBankId: Value(b),
        activeDueDate: Value(today.add(const Duration(days: 7))),
      ),
    );
    SmsParsedUpdate event(bool receipt) => SmsParsedUpdate(
      smsId: receipt ? 1 : 2,
      smsDateMs: t.millisecondsSinceEpoch,
      type: receipt
          ? SmsUpdateType.paymentConfirmation
          : SmsUpdateType.bankDebit,
      bankName: 'HDFC',
      last4: receipt ? '4821' : '0001',
      amount: 1000,
      referenceId: 'synthetic-reference-1',
      strongReference: true,
      summary: 'Test',
    );
    final service = Discovery(db, repo);
    await service.ingest(
      [event(true), event(false)],
      auto: true,
      reminders: false,
    );
    expect((await repo.getCardById(c))!.paidAmount, 0);
    await service.setSettlement(true);
    await service.settleConfirmedReferences(reminders: false);
    expect((await repo.getCardById(c))!.paidAmount, 1000);
    await service.settleConfirmedReferences(reminders: false);
    expect((await db.select(db.paymentHistory).get()).length, 1);
    await service.eraseImported();
    expect((await repo.getCardById(c))!.paidAmount, 0);
    await service.ingest(
      [event(true), event(false)],
      auto: true,
      reminders: false,
    );
    expect((await db.select(db.bankTransactions).get()).length, 0);
    expect(
      (await db.select(db.bankAccounts).getSingle()).balanceKnown,
      isFalse,
    );
  });

  for (final reverse in [false, true]) {
    test(
      '09 independent EMI receipt and debit linked once, receipt first $reverse',
      () async {
        final id = await bank(9000, '0001');
        final service = Discovery(db, repo);
        await service.setSettlement(true, emi: true);
        await db
            .into(db.loans)
            .insert(
              LoansCompanion.insert(
                lenderName: 'ICICI',
                loanName: 'Synthetic',
                emiDay: today.day,
                totalEmis: 12,
                emiAmount: const Value(1000),
                linkedBankAccountId: Value(id),
              ),
            );
        final date = DateTime.now().millisecondsSinceEpoch;
        final debit = RawSmsEnvelope(
          id: 20,
          dateMs: date,
          sender: 'VM-HDFCBK',
          body: 'A/c XX0001 debited Rs.1,000 for NACH EMI Ref DEMO000042',
        );
        final receipt = RawSmsEnvelope(
          id: 21,
          dateMs: date,
          sender: 'VM-ICICIB',
          body:
              'EMI payment of Rs.1,000 received from A/c XX0001 Ref DEMO000042',
        );
        final upcoming = RawSmsEnvelope(
          id: 22,
          dateMs: date,
          sender: 'VM-ICICIB',
          body: 'Upcoming EMI Rs.1,000 will be debited from A/c XX0001 Ref DEMO000042',
        );
        Future<void> add(RawSmsEnvelope row) async => service.ingest(
          await parsePage([row]),
          auto: true,
          reminders: false,
        );
        await add(upcoming);
        await add(reverse ? receipt : debit);
        expect(await db.select(db.paymentHistory).get(), isEmpty);
        await add(reverse ? debit : receipt);
        await add(receipt);
        await add(debit);
        final payment = await db.select(db.paymentHistory).getSingle();
        final tx = await db.select(db.bankTransactions).getSingle();
        expect(payment.entityType, 'loan');
        expect(payment.bankTxId, tx.id);
        expect(payment.ownsDebit, false);
        expect((await db.select(db.loans).getSingle()).paidEmis, 1);
        await repo.toggleLoanPaid(
          await db.select(db.loans).getSingle(),
          markPaid: false,
          remindersEnabled: false,
        );
        await add(receipt);
        expect((await db.select(db.loans).getSingle()).paidEmis, 0);
        expect(await db.select(db.bankTransactions).get(), hasLength(1));
      },
    );
  }
  test('13 invalid same-vault funding links and missing money fail before replacement', () async {
    final id = await addCard();
    final data = await repo.exportSnapshot();
    final card = data['creditCards'].single;
    card['fundingBankId'] = 999;
    await expectLater(
      repo.importSnapshot(data, remindersEnabled: false),
      throwsFormatException,
    );
    card['fundingBankId'] = null;
    card.remove('paidAmount');
    await expectLater(
      repo.importSnapshot(data, remindersEnabled: false),
      throwsFormatException,
    );
    expect((await repo.getCardById(id))!.totalDue, 5000);
  });

  test('10 bounded live jobs resume then overlap to catch late alerts without replay', () async {
    final service = Discovery(db, repo);
    final rows = <int>[2, 3, 4];
    Future<ScanStats> run() => service.scan(
      scope: 'live-overlap',
      since: 0,
      maxPages: 2,
      repeatWindow: true,
      allowed: () async => true,
      read: ({required lastDateMs, required lastId}) async => [
        for (final id in rows.where((id) => id > lastId).take(1))
          RawSmsEnvelope(
            id: id,
            sender: 'VM-HDFCBK',
            dateMs: today.millisecondsSinceEpoch,
            body:
                'Sent Rs.10.00 From HDFC Bank A/c *0001 To SELF Ref DEMO0000$id',
          ),
      ],
    );
    expect((await run()).complete, false);
    rows.insert(0, 1);
    expect((await run()).complete, true);
    expect(await db.select(db.standardRecords).get(), hasLength(3));
    for (int i = 0; i < 3; i++) {
      await run();
    }
    expect(await db.select(db.standardRecords).get(), hasLength(4));
  });
}
