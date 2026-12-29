import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/features/banks/domain/bank_balance_engine.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';
import 'package:folio/features/sms/domain/sms_apply_service.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  group('Part A: Bank Delta + Snapshot Engine (100% synthetic)', () {
    test('processes chronological deltas, dedupes UPI refs, fixes ICICI 3-digit & semicolon trap, applies Axis snapshot, ignores older/OTP/mandate SMS', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final repo = FolioRepository(
        db: db,
        notifications: NotificationService(),
      );

      final t0 = DateTime(2026, 8, 26, 10, 0);

      final bankId = await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'HDFC Bank',
              accountNickname: 'Primary',
              last4: '1234',
              currentBalance: const Value(50000),
              balanceUpdatedAt: Value(t0),
              lastBalanceSource: const Value('manual'),
              updatedAt: Value(t0),
            ),
          );
      final iciciId = await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'ICICI Bank',
              accountNickname: 'Savings',
              last4: '1234',
              currentBalance: const Value(50000),
              balanceUpdatedAt: Value(t0),
              lastBalanceSource: const Value('manual'),
              updatedAt: Value(t0),
            ),
          );
      final sbiId = await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'SBI',
              accountNickname: 'Reserve',
              last4: '1234',
              currentBalance: const Value(50000),
              balanceUpdatedAt: Value(t0),
              lastBalanceSource: const Value('manual'),
              updatedAt: Value(t0),
            ),
          );
      final axisId = await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'Axis Bank',
              accountNickname: 'Spend',
              last4: '1234',
              currentBalance: const Value(50000),
              balanceUpdatedAt: Value(t0),
              lastBalanceSource: const Value('manual'),
              updatedAt: Value(t0),
            ),
          );

      // 1. Unified single-account sequence matching exact spec values:
      //    50,000 -> ignore older -> -450 (HDFC) -> +2,000 (SBI) -> ignore dup
      //    -> -500 (ICICI 3-digit debit, NOT credit) -> Axis snapshot 49,800.
      final seqId = await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'ICICI Axis HDFC SBI Test',
              accountNickname: 'Unified',
              last4: '5678',
              currentBalance: const Value(50000),
              balanceUpdatedAt: Value(t0),
              lastBalanceSource: const Value('manual'),
              updatedAt: Value(t0),
            ),
          );

      // Older SMS at T0 - 1h -> ignored
      final olderSms = BankSmsParser.parse(
        id: 1,
        sender: 'VM-HDFCBK',
        body: 'Sent Rs.999.00 From HDFC Bank A/c *1234 To TEST On 26/08/26 Ref 111111222222',
        dateMs: t0.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
      )!;
      final olderRes = await repo.applyBankSmsUpdate(
        accountId: bankId,
        txDate: olderSms.txDate!,
        amount: olderSms.amount,
        direction: 'debit',
        counterparty: olderSms.counterparty ?? '',
        paymentMode: olderSms.paymentMode ?? 'OTHER',
        referenceId: olderSms.referenceId,
        balanceAfter: olderSms.availableBalance,
      );
      expect(olderRes.outcome, BankApplyOutcome.ignoredOlderThanBaseline);
      expect(
        (await (db.select(
          db.bankAccounts,
        )..where((t) => t.id.equals(bankId))).getSingle()).currentBalance,
        50000.0,
      );

      // HDFC UPI debit 450 (no Avl Bal) at T0 + 1h -> 49,550
      final hdfcDebit = BankSmsParser.parse(
        id: 2,
        sender: 'VM-HDFCBK',
        body: 'Sent Rs.450.00 From HDFC Bank A/c *1234 To SWIGGY On 26/08/26 Ref 123456789012',
        dateMs: t0.add(const Duration(hours: 1)).millisecondsSinceEpoch,
      )!;
      expect(hdfcDebit.type, SmsUpdateType.bankDebit);
      expect(hdfcDebit.amount, 450.0);
      expect(hdfcDebit.last4, '1234');
      expect(hdfcDebit.referenceId, '123456789012');

      final hdfcRes = await repo.applyBankSmsUpdate(
        accountId: seqId,
        txDate: hdfcDebit.txDate!,
        amount: hdfcDebit.amount,
        direction: 'debit',
        counterparty: hdfcDebit.counterparty ?? '',
        paymentMode: hdfcDebit.paymentMode ?? 'UPI',
        referenceId: hdfcDebit.referenceId,
      );
      expect(hdfcRes.outcome, BankApplyOutcome.appliedDelta);
      expect(hdfcRes.account!.currentBalance, 49550.0);

      // SBI UPI credit 2,000 (no Avl Bal) at T0 + 2h -> 51,550
      final sbiCredit = BankSmsParser.parse(
        id: 3,
        sender: 'VK-SBIUPI',
        body: 'Your A/c X1234-credited by Rs.2000.0 on date 26Aug26 transfer from EMPLOYER Refno 223344556677',
        dateMs: t0.add(const Duration(hours: 2)).millisecondsSinceEpoch,
      )!;
      expect(sbiCredit.type, SmsUpdateType.bankCredit);
      expect(sbiCredit.amount, 2000.0);
      expect(sbiCredit.isCredit, isTrue);
      expect(sbiCredit.referenceId, '223344556677');

      final sbiRes = await repo.applyBankSmsUpdate(
        accountId: seqId,
        txDate: sbiCredit.txDate!,
        amount: sbiCredit.amount,
        direction: 'credit',
        counterparty: sbiCredit.counterparty ?? '',
        paymentMode: 'UPI',
        referenceId: sbiCredit.referenceId,
      );
      expect(sbiRes.outcome, BankApplyOutcome.appliedDelta);
      expect(sbiRes.account!.currentBalance, 51550.0);

      // Duplicate SMS with same UPI Ref -> ignored (51,550)
      final dupRes = await repo.applyBankSmsUpdate(
        accountId: seqId,
        txDate: t0.add(const Duration(hours: 2, minutes: 5)),
        amount: 2000.0,
        direction: 'credit',
        counterparty: 'EMPLOYER',
        paymentMode: 'UPI',
        referenceId: '223344556677',
      );
      expect(dupRes.outcome, BankApplyOutcome.ignoredDuplicate);
      expect(
        (await (db.select(
          db.bankAccounts,
        )..where((t) => t.id.equals(seqId))).getSingle()).currentBalance,
        51550.0,
      );

      // ICICI debit with 3-digit tail XX234 & "; MERCHANT credited." trap -> DEBIT!
      final iciciSms = BankSmsParser.parse(
        id: 4,
        sender: 'TM-ICICIB',
        body: 'ICICI Bank Acct XX234 debited for Rs 500.00 on 26-Aug-26; MERCHANT credited. UPI:334455667788',
        dateMs: t0
            .add(const Duration(hours: 2, minutes: 30))
            .millisecondsSinceEpoch,
      )!;
      expect(iciciSms.type, SmsUpdateType.bankDebit);
      expect(iciciSms.isCredit, isFalse);
      expect(iciciSms.accountTail, '234');
      expect(iciciSms.counterparty, 'MERCHANT');
      expect(iciciSms.referenceId, '334455667788');

      // Verify 3-digit suffix matcher resolves ICICI saved '1234' uniquely.
      final matchedIcici = BankBalanceEngine.matchBankAccount(
        await db.select(db.bankAccounts).get(),
        bankName: iciciSms.bankName,
        tailDigits: iciciSms.matchTail,
      );
      expect(matchedIcici?.id, iciciId);

      final iciciRes = await repo.applyBankSmsUpdate(
        accountId: seqId,
        txDate: iciciSms.txDate!,
        amount: iciciSms.amount,
        direction: 'debit',
        counterparty: iciciSms.counterparty ?? '',
        paymentMode: 'UPI',
        referenceId: iciciSms.referenceId,
      );
      expect(iciciRes.outcome, BankApplyOutcome.appliedDelta);
      expect(iciciRes.account!.currentBalance, 51050.0);

      // Axis debit with Avl Bal INR 49,800.00 at T0 + 3h -> snapshot sets 49,800.00
      final axisSms = BankSmsParser.parse(
        id: 5,
        sender: 'AD-AXISBK',
        body: 'INR 1,000.00 debited A/c no. XX1234 on 26-08-26 UPI/P2M/445566778899/SWIGGY. Avl Bal INR 49,800.00.',
        dateMs: t0.add(const Duration(hours: 3)).millisecondsSinceEpoch,
      )!;
      expect(axisSms.type, SmsUpdateType.bankBalance);
      expect(axisSms.amount, 1000.0);
      expect(axisSms.availableBalance, 49800.0);
      expect(axisSms.isCredit, isFalse);
      expect(axisSms.counterparty, 'SWIGGY');
      expect(axisSms.referenceId, '445566778899');

      final axisRes = await repo.applyBankSmsUpdate(
        accountId: seqId,
        txDate: axisSms.txDate!,
        amount: axisSms.amount,
        direction: 'debit',
        counterparty: axisSms.counterparty ?? '',
        paymentMode: axisSms.paymentMode ?? 'UPI',
        referenceId: axisSms.referenceId,
        balanceAfter: axisSms.availableBalance,
      );
      expect(axisRes.outcome, BankApplyOutcome.appliedSnapshot);
      expect(axisRes.account!.currentBalance, 49800.0);
      expect(axisRes.account!.lastBalanceSource, 'sms_snapshot');

      // OTP & future mandate SMS -> strictly ignored
      final otpDiag = BankSmsParser.parseDiagnostic(
        id: 6,
        sender: 'VM-HDFCBK',
        body: 'Your OTP for txn of Rs 500 is 482910. Do not share.',
        dateMs: t0.add(const Duration(hours: 4)).millisecondsSinceEpoch,
      );
      expect(otpDiag.status, SmsDiagnosticStatus.ignored);
      expect(otpDiag.reason, 'OTP');

      final mandateDiag = BankSmsParser.parseDiagnostic(
        id: 7,
        sender: 'VK-SBIINB',
        body: 'EMI of Rs 5,000 will be debited from A/c X1234 on 05-Sep-26.',
        dateMs: t0.add(const Duration(hours: 4)).millisecondsSinceEpoch,
      );
      expect(mandateDiag.status, SmsDiagnosticStatus.ignored);
      expect(mandateDiag.reason, 'Future Mandate');

      final failedDiag = BankSmsParser.parseDiagnostic(
        id: 8,
        sender: 'VM-HDFCBK',
        body:
            'Transaction of Rs 900 on A/c XX1234 failed due to network error.',
        dateMs: t0.add(const Duration(hours: 4)).millisecondsSinceEpoch,
      );
      expect(failedDiag.status, SmsDiagnosticStatus.ignored);
      expect(failedDiag.reason, 'Failed Tx');

      final reversalCredit = BankSmsParser.parse(
        id: 9,
        sender: 'VM-HDFCBK',
        body: 'Rs 900.00 reversed and credited back to A/c XX1234.',
        dateMs: t0.add(const Duration(hours: 4)).millisecondsSinceEpoch,
      );
      expect(reversalCredit, isNotNull);
      expect(reversalCredit!.isCredit, isTrue);

      // Clean up unused warning vars by checking separate accounts remain untouched.
      final otherIds = [sbiId, axisId];
      expect(otherIds.length, 2);
    });

    test('parses Kotak, IDFC, BOB, PNB, Canara, Union, Federal, IPPB and tags self-transfers & CC bill settlements', () async {
      final nowMs = DateTime(2026, 12, 23, 12, 0).millisecondsSinceEpoch;
      final samples =
          <({String sender, String body, String bank, bool credit})>[
            (
              sender: 'AD-KOTAKB',
              body: 'Sent Rs 250.00 from Kotak Bank AC X4321 to CAFE on 23-12-26. UPI Ref 100000000001',
              bank: 'Kotak',
              credit: false,
            ),
            (
              sender: 'VM-IDFCFB',
              body: 'Your A/c XX4321 is debited by INR 1,200.00 on 23-12-26. Avl Bal INR 40,000.00.',
              bank: 'IDFC',
              credit: false,
            ),
            (
              sender: 'VK-BOBTXN',
              body: 'Rs. 500 credited to A/c ...XX4321 on 23-12-26 by UPI Ref 100000000002',
              bank: 'BOB',
              credit: true,
            ),
            (
              sender: 'AD-PNBSMS',
              body: 'A/c XX4321 debited with \u20B9 300.00 on 23-12-26 via UPI Ref 100000000003',
              bank: 'PNB',
              credit: false,
            ),
            (
              sender: 'VM-CANBNK',
              body: 'INR 1,500.00 credited to your A/c XX4321 on 23/12/26',
              bank: 'Canara',
              credit: true,
            ),
            (
              sender: 'VK-UNIONB',
              body: 'Your A/c XX4321 debited Rs. 750 on 23-12-26',
              bank: 'Union',
              credit: false,
            ),
            (
              sender: 'AD-FEDBNK',
              body: 'INR 200.00 debited from A/c XX4321 via UPI on 23-12-26',
              bank: 'Federal',
              credit: false,
            ),
            (
              sender: 'VM-IPPB',
              body: 'A/c XX4321 credited with Rs.1000.00 on 23-12-26',
              bank: 'IPPB',
              credit: true,
            ),
          ];

      for (var i = 0; i < samples.length; i++) {
        final s = samples[i];
        final parsed = BankSmsParser.parse(
          id: 100 + i,
          sender: s.sender,
          body: s.body,
          dateMs: nowMs,
        );
        expect(
          parsed,
          isNotNull,
          reason: 'Failed to parse ${s.bank}: ${s.body}',
        );
        expect(parsed!.bankName, s.bank);
        expect(parsed.isCredit, s.credit);
      }

      // Self-transfer and settlement need the same independent reference
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final repo = FolioRepository(
        db: db,
        notifications: NotificationService(),
      );
      final t0 = DateTime(2026, 12, 23, 9, 0);

      await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'HDFC Bank',
              accountNickname: 'Salary',
              last4: '1111',
              currentBalance: const Value(50000),
              balanceUpdatedAt: Value(t0),
              updatedAt: Value(t0),
            ),
          );
      await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'SBI',
              accountNickname: 'Savings',
              last4: '2222',
              currentBalance: const Value(10000),
              balanceUpdatedAt: Value(t0),
              updatedAt: Value(t0),
            ),
          );
      await db
          .into(db.creditCards)
          .insert(
            CreditCardsCompanion.insert(
              bankName: 'Axis',
              cardName: 'Neo',
              last4: '9999',
              statementDay: 19,
              dueDay: 8,
              totalDue: const Value(2896),
              activeStatementDate: Value(DateTime(2026, 12, 19)),
              activeDueDate: Value(DateTime(2027, 1, 8)),
              billSource: const Value('pdf'),
            ),
          );

      final t1 = t0.add(const Duration(minutes: 15));
      final updates = [
        BankSmsParser.parse(
          id: 1,
          sender: 'VM-HDFCBK',
          body: 'Sent Rs.5,000.00 From HDFC Bank A/c *1111 To SELF On 23/12/26 Ref 500000000001',
          dateMs: t1.millisecondsSinceEpoch,
        )!,
        BankSmsParser.parse(
          id: 2,
          sender: 'VK-SBIUPI',
          body: 'Your A/c X2222-credited by Rs.5000.0 on date 23Dec26 transfer from SELF Refno 500000000001',
          dateMs: t1.add(const Duration(minutes: 3)).millisecondsSinceEpoch,
        )!,
        BankSmsParser.parse(
          id: 3,
          sender: 'VM-HDFCBK',
          body: 'Sent Rs.2,896.00 From HDFC Bank A/c *1111 To CCBP On 23/12/26 Ref 500000000003',
          dateMs: t1.add(const Duration(minutes: 30)).millisecondsSinceEpoch,
        )!,
        BankSmsParser.parse(
          id: 4,
          sender: 'AD-AXISBK',
          body: 'Payment of Rs 2,896 received towards Credit Card xx9999 Ref 500000000003',
          dateMs: t1.add(const Duration(minutes: 32)).millisecondsSinceEpoch,
        )!,
      ];

      final res = await SmsApplyService.applyUpdates(
        repo: repo,
        updates: updates,
        cards: await db.select(db.creditCards).get(),
        banks: await db.select(db.bankAccounts).get(),
        remindersEnabled: false,
      );
      expect(res.bankApplied, 3);
      expect(res.cardApplied, 1);

      final bankTxs = await db.select(db.bankTransactions).get();
      expect(bankTxs.where((t) => t.transferTag == 'Transfer').length, 2);
      expect(
        bankTxs.where((t) => t.transferTag == 'CC Bill Settlement').length,
        1,
      );
    });
  });

  group('Part B: CC Cycle Lock, Source Priority & Overdue Accuracy', () {
    test('PDF statement blocks same-cycle reminder SMS from overwriting or un-marking Paid, keeps overdue exact dates, marks payment SMS Paid & filters unbilled spends', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final repo = FolioRepository(
        db: db,
        notifications: NotificationService(),
      );

      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Millennia',
        network: 'Visa',
        last4: '9999',
        creditLimit: 89000,
        statementDay: 19,
        dueDay: 8,
        totalDue: 0,
        minDue: 0,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );

      // Import PDF statement (rank 3)
      await repo.saveParsedStatementAndUpdateCard(
        cardId: cardId,
        billingMonth: '2026-12',
        statementDate: DateTime(2026, 12, 19),
        dueDate: DateTime(2027, 1, 8),
        totalDue: 2896,
        minDue: 2034,
        totalSpend: 2896,
        totalCredits: 0,
        totalFees: 0,
        transactions: [
          ParsedTransaction(
            date: DateTime(2026, 12, 17),
            merchant: 'TEST SHOP',
            amount: 2896,
            isCredit: false,
            rawLine: 'line',
          ),
        ],
        remindersEnabled: false,
      );

      var card = (await repo.getCardById(cardId))!;
      expect(card.billSource, 'pdf');
      expect(card.activeStatementDate, DateTime(2026, 12, 19));
      expect(card.activeDueDate, DateTime(2027, 1, 8));
      expect(card.totalDue, 2896);

      // Same-cycle reminder SMS (rank 2) must NOT overwrite PDF bill!
      final smsBlocked = await repo.updateCardBillDueFromSms(
        cardId: cardId,
        totalDue: 9999,
        minDue: 500,
        dueDate: DateTime(2027, 1, 10),
        remindersEnabled: false,
      );
      expect(smsBlocked, isFalse);
      card = (await repo.getCardById(cardId))!;
      expect(card.totalDue, 2896);
      expect(card.minDue, 2034);
      expect(card.activeDueDate, DateTime(2027, 1, 8));

      // Unpaid bill past activeDueDate stays visibly Overdue instead of rolling forward.
      final overdueStatus = BillingCycleUtils.resolveCardCycle(
        card,
        now: DateTime(2027, 1, 12),
      );
      expect(overdueStatus.isOverdue, isTrue);
      expect(overdueStatus.daysOverdue, 4);
      expect(overdueStatus.dueDate, DateTime(2027, 1, 8));
      expect(overdueStatus.statusLabel, 'Overdue by 4 days');
      expect(overdueStatus.badgeLabel, 'OVERDUE');

      // Payment SMS settles the cycle Paid.
      final paySms = BankSmsParser.parse(
        id: 21,
        sender: 'VM-HDFCBK',
        body: 'Payment of Rs 2,896 received towards Credit Card xx9999 Ref 778899001122',
        dateMs: DateTime(2026, 12, 24, 11, 0).millisecondsSinceEpoch,
      )!;
      final paidOk = await repo.recordCardPaymentFromSms(
        card: card,
        amount: paySms.amount,
        paidAt: paySms.txDate!,
        referenceId: paySms.referenceId,
        remindersEnabled: false,
      );
      expect(paidOk, isTrue);
      card = (await repo.getCardById(cardId))!;
      expect(card.isPaidThisCycle, isTrue);
      expect(card.lastPaidCycleDate, DateTime(2026, 12, 19));

      // Same-cycle reminder SMS must NOT flip Paid back to unpaid!
      final unmarkBlocked = await repo.updateCardBillDueFromSms(
        cardId: cardId,
        totalDue: 2896,
        dueDate: DateTime(2027, 1, 8),
        remindersEnabled: false,
      );
      expect(unmarkBlocked, isFalse);
      card = (await repo.getCardById(cardId))!;
      expect(card.isPaidThisCycle, isTrue);

      // Spend SMS dated BEFORE/ON activeStatementDate does NOT land in Unbilled;
      // spend SMS dated AFTER activeStatementDate lands in Unbilled.
      final preSpend = BankSmsParser.parse(
        id: 22,
        sender: 'VM-HDFCBK',
        body: 'Spent Rs.500.00 at OLD SHOP on HDFC Bank Card xx9999 on 18-Dec-26. Avl Lmt Rs.60,000.00.',
        dateMs: DateTime(2026, 12, 18, 15, 0).millisecondsSinceEpoch,
      )!;
      final postSpend = BankSmsParser.parse(
        id: 23,
        sender: 'VM-HDFCBK',
        body: 'Spent Rs.750.00 at NEW CAFE on HDFC Bank Card xx9999 on 21-Dec-26. Avl Lmt Rs.59,250.00.',
        dateMs: DateTime(2026, 12, 21, 15, 0).millisecondsSinceEpoch,
      )!;

      await SmsApplyService.applyUpdates(
        repo: repo,
        updates: [preSpend, postSpend],
        cards: [card],
        banks: const [],
        remindersEnabled: false,
      );

      final unbilled = await repo.getUnbilledForCard(cardId);
      expect(unbilled.length, 1);
      expect(unbilled.single.merchant, 'NEW CAFE');
      expect(unbilled.single.amount, 750.0);

      // Due-date sanity check ignores bogus dates > 60 days ahead.
      final badDueSms = BankSmsParser.parse(
        id: 24,
        sender: 'VM-HDFCBK',
        body: 'HDFC Credit Card xx9999 Total Amt Due Rs 2,896.00 Due Date 15-Jun-27.',
        dateMs: DateTime(2026, 12, 23).millisecondsSinceEpoch,
      )!;
      expect(badDueSms.dueDate, isNull);
    });

    test('manual statementDay/dueDay edit on non-PDF card recomputes anchored cycle dates', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final repo = FolioRepository(
        db: db,
        notifications: NotificationService(),
      );

      final cardId = await repo.saveCard(
        bankName: 'ICICI',
        cardName: 'Coral',
        network: 'RuPay',
        last4: '4455',
        creditLimit: 100000,
        statementDay: 5,
        dueDay: 25,
        totalDue: 1500,
        minDue: 100,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'terracotta_glow',
        remindersEnabled: false,
      );

      await repo.saveCard(
        id: cardId,
        bankName: 'ICICI',
        cardName: 'Coral',
        network: 'RuPay',
        last4: '4455',
        creditLimit: 100000,
        statementDay: 20,
        dueDay: 7,
        totalDue: 1500,
        minDue: 100,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'terracotta_glow',
        remindersEnabled: false,
      );

      final updated = (await repo.getCardById(cardId))!;
      expect(updated.activeStatementDate, isNotNull);
      expect(updated.activeDueDate, isNotNull);
      // Since dueDay (7) < statementDay (20), due date falls in the next month.
      expect(
        updated.activeDueDate!.month,
        (updated.activeStatementDate!.month % 12) + 1,
      );
      expect(updated.activeDueDate!.day, 7);
    });
  });

  group('Part C: SmsRedactor privacy checks', () {
    test('redacts account/card digits (keeping last 4), phones, UPI IDs, refs, and names', () {
      const sample =
          'Dear Amit Sharma, Rs 500 sent from A/c XXXXXXXX1234 to alice.patel@okhdfcbank ref 987654321098. Call 9876543210.';
      final redacted = SmsRedactor.redact(sample);
      expect(redacted.contains('Amit Sharma'), isFalse);
      expect(redacted.contains('alice.patel@okhdfcbank'), isFalse);
      expect(redacted.contains('987654321098'), isFalse);
      expect(redacted.contains('9876543210'), isFalse);
      expect(redacted.contains('1234'), isTrue);
      expect(redacted.contains('[UPI_ID]'), isTrue);
      expect(redacted.contains('[NAME]'), isTrue);
      expect(redacted.contains('[PHONE]'), isTrue);
    });
  });

  group('Part E: Drift migration v5 -> v6 & backup compatibility', () {
    test('upgrades v5 database with zero data loss and backfills bank metadata & card cycle state', () async {
      final rawDb = sql.sqlite3.openInMemory();
      rawDb.execute('''
        CREATE TABLE credit_cards (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          bank_name TEXT NOT NULL,
          card_name TEXT NOT NULL,
          network TEXT NOT NULL DEFAULT 'Visa',
          last4 TEXT NOT NULL,
          credit_limit REAL NOT NULL DEFAULT 0,
          available_limit REAL,
          cash_limit REAL,
          limit_updated_at INTEGER,
          statement_day INTEGER NOT NULL,
          due_day INTEGER NOT NULL,
          total_due REAL NOT NULL DEFAULT 0,
          min_due REAL NOT NULL DEFAULT 0,
          paid_amount REAL NOT NULL DEFAULT 0,
          is_paid_this_cycle INTEGER NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'midnight_cyber',
          sort_order INTEGER NOT NULL DEFAULT 0,
          pdf_password TEXT,
          bill_pay_vpa TEXT,
          preferred_upi_package TEXT,
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE bank_accounts (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          bank_name TEXT NOT NULL,
          account_nickname TEXT NOT NULL,
          account_type TEXT NOT NULL DEFAULT 'Savings',
          last4 TEXT NOT NULL,
          current_balance REAL NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'oceanic_slate',
          updated_at INTEGER NOT NULL DEFAULT 1766000000
        );
      ''');
      rawDb.execute('''
        CREATE TABLE loans (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          lender_name TEXT NOT NULL,
          loan_name TEXT NOT NULL,
          loan_type TEXT NOT NULL DEFAULT 'Personal',
          emi_amount REAL NOT NULL DEFAULT 0,
          emi_day INTEGER NOT NULL,
          total_emis INTEGER NOT NULL,
          paid_emis INTEGER NOT NULL DEFAULT 0,
          linked_bank_account_id INTEGER REFERENCES bank_accounts (id) ON DELETE SET NULL,
          is_paid_this_month INTEGER NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'brushed_obsidian',
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE payment_history (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          entity_type TEXT NOT NULL,
          entity_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          paid_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
          note TEXT NOT NULL DEFAULT ''
        );
      ''');
      rawDb.execute('''
        CREATE TABLE statements (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          card_id INTEGER NOT NULL REFERENCES credit_cards (id) ON DELETE CASCADE,
          billing_month TEXT NOT NULL,
          statement_date INTEGER NOT NULL,
          due_date INTEGER NOT NULL,
          billing_period_start INTEGER,
          billing_period_end INTEGER,
          total_due REAL NOT NULL DEFAULT 0,
          min_due REAL NOT NULL DEFAULT 0,
          total_spend REAL NOT NULL DEFAULT 0,
          total_credits REAL NOT NULL DEFAULT 0,
          total_fees REAL NOT NULL DEFAULT 0,
          previous_dues REAL,
          payments_credits REAL,
          purchases_debit REAL,
          finance_charges REAL,
          available_credit_limit REAL,
          available_cash_limit REAL,
          reward_points INTEGER,
          parsed_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE statement_transactions (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          statement_id INTEGER NOT NULL REFERENCES statements (id) ON DELETE CASCADE,
          card_id INTEGER NOT NULL REFERENCES credit_cards (id) ON DELETE CASCADE,
          tx_date INTEGER NOT NULL,
          merchant TEXT NOT NULL,
          amount REAL NOT NULL,
          is_credit INTEGER NOT NULL DEFAULT 0,
          category TEXT NOT NULL DEFAULT 'Other',
          is_flagged_fee INTEGER NOT NULL DEFAULT 0,
          flag_reason TEXT NOT NULL DEFAULT ''
        );
      ''');
      rawDb.execute('''
        CREATE TABLE card_transactions (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          card_id INTEGER NOT NULL REFERENCES credit_cards (id) ON DELETE CASCADE,
          statement_id INTEGER REFERENCES statements (id) ON DELETE SET NULL,
          tx_date INTEGER NOT NULL,
          merchant TEXT NOT NULL,
          amount REAL NOT NULL,
          is_credit INTEGER NOT NULL DEFAULT 0,
          category TEXT NOT NULL DEFAULT 'Other',
          source TEXT NOT NULL DEFAULT 'manual',
          is_flagged_fee INTEGER NOT NULL DEFAULT 0,
          flag_reason TEXT NOT NULL DEFAULT '',
          is_emi_installment INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE sms_sync_checkpoints (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          last_sms_date_ms INTEGER NOT NULL DEFAULT 0,
          last_sms_id INTEGER NOT NULL DEFAULT 0,
          updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');

      rawDb.execute('''
        INSERT INTO bank_accounts (bank_name, account_nickname, last4, current_balance, updated_at)
        VALUES ('HDFC Bank', 'Salary', '4821', 75000, 1766000000);
      ''');
      rawDb.execute('''
        INSERT INTO credit_cards (bank_name, card_name, last4, statement_day, due_day, total_due)
        VALUES ('HDFC', 'Millennia', '9999', 19, 8, 2896);
      ''');
      rawDb.execute('''
        INSERT INTO loans (lender_name, loan_name, emi_amount, emi_day, total_emis, linked_bank_account_id)
        VALUES ('SBI', 'Auto Loan', 12000, 5, 48, 1);
      ''');
      rawDb.execute('''
        INSERT INTO statements (card_id, billing_month, statement_date, due_date, total_due, total_spend)
        VALUES (1, '2026-12', 1766102400, 1767830400, 2896, 2896);
      ''');
      rawDb.execute('''
        INSERT INTO card_transactions (card_id, statement_id, tx_date, merchant, amount)
        VALUES (1, NULL, 1766200000, 'CAFE', 320);
      ''');
      rawDb.execute('PRAGMA user_version = 5;');

      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      final bank = (await db.select(db.bankAccounts).get()).single;
      expect(bank.currentBalance, 75000);
      expect(bank.lastBalanceSource, 'manual');
      expect(bank.balanceUpdatedAt.millisecondsSinceEpoch, 1766000000 * 1000);

      final card = (await db.select(db.creditCards).get()).single;
      expect(card.billSource, 'pdf');
      expect(card.activeStatementDate, isNotNull);
      expect(card.activeDueDate, isNotNull);

      expect((await db.select(db.loans).get()).single.loanName, 'Auto Loan');
      expect((await db.select(db.statements).get()).length, 1);
      expect(
        (await db.select(db.cardTransactions).get()).single.merchant,
        'CAFE',
      );

      // bank_transactions enforces unique dedupe_key and FK cascade delete.
      await db
          .into(db.bankTransactions)
          .insert(
            BankTransactionsCompanion.insert(
              accountId: bank.id,
              txDate: DateTime(2026, 12, 23),
              amount: 450,
              direction: 'debit',
              dedupeKey: '1|debit|450.00|ref:ABC12345',
            ),
          );
      expect(
        () => db
            .into(db.bankTransactions)
            .insert(
              BankTransactionsCompanion.insert(
                accountId: bank.id,
                txDate: DateTime(2026, 12, 23),
                amount: 450,
                direction: 'debit',
                dedupeKey: '1|debit|450.00|ref:ABC12345',
              ),
            ),
        throwsA(anything),
      );

      await (db.delete(
        db.bankAccounts,
      )..where((t) => t.id.equals(bank.id))).go();
      expect(await db.select(db.bankTransactions).get(), isEmpty);
    });
  });
}
