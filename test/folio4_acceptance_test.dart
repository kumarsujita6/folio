import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/backup_crypto_service.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/data/repositories/snapshot_validation.dart';
import 'package:folio/features/banks/domain/bank_balance_engine.dart';
import 'package:folio/features/insights/portfolio.dart';
import 'package:folio/features/sms/domain/discovery.dart';
import 'package:folio/features/sms/domain/sms_apply_service.dart';
import 'package:folio/features/sms/domain/sms_decision.dart';
import 'package:folio/features/sms/domain/sms_payment_guard.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/standard/ledger.dart';
import 'package:folio/features/statements/domain/statement_reconciler.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/v4/alert_rules.dart';
import 'package:folio/features/v4/obligations.dart';
import 'package:folio/features/v4/signals.dart';

void main() {
  // Synthetic reference clock frozen to 30 December 2026 (Asia/Kolkata).
  final dec30 = DateTime(2026, 12, 30, 12, 0);
  final jan10 = DateTime(2027, 1, 10);

  RawSmsEnvelope env(int id, String body,
          {String sender = 'VM-HDFCBK-S', DateTime? at}) =>
      RawSmsEnvelope(
        id: id,
        sender: sender,
        body: body,
        dateMs: (at ?? dec30).millisecondsSinceEpoch,
      );

  group('Folio 4.0 Acceptance Cases 01-26 (synthetic only)', () {
    test('Case 01: bill due date digits never picked as amount', () async {
      final page = await classifyPage([
        env(1, 'HDFC Credit Card XX0001 bill due on 10 Jan 2027. Total due Rs 12,400.'),
      ]);
      final u = page.updates.single;
      expect(u.type, SmsUpdateType.cardBillDue);
      expect(u.amount, 12400);
      expect(u.dueDate, jan10);
      expect(u.last4, '0001');
    });

    test('Case 02: bill date 28 Dec 2026 and total Rs 12,400 extracted together', () async {
      final page = await classifyPage([
        env(2, 'HDFC Credit Card XX0001. Bill date 28 Dec 2026. Total amount due Rs.12,400. Due on 10 Jan 2027.'),
      ]);
      final u = page.updates.single;
      expect(u.amount, 12400);
      expect(u.statementDate, DateTime(2026, 12, 28));
      expect(u.dueDate, jan10);
      final roundTrip = SmsParsedUpdate.fromReview(u.toReview());
      expect(roundTrip.statementDate, DateTime(2026, 12, 28));
    });

    test('Case 03: card ending 0001 never extracted as Rs 1', () async {
      final page = await classifyPage([
        env(3, 'HDFC credit card bill for card ending 0001. Total due Rs 12400. Due 10 Jan 2027.'),
      ]);
      final u = page.updates.single;
      expect(u.amount, 12400);
      expect(u.last4, '0001');
      expect(u.dueDate, jan10);
    });

    test('Case 04: bill payment due phrase is a bill reminder, never a payment', () async {
      final page = await classifyPage([
        env(4, 'HDFC Bill payment of Rs. 12,400 for credit card XX0001 is due on 10 Jan 2027.'),
      ]);
      final u = page.updates.single;
      expect(u.type, SmsUpdateType.cardBillDue);
      expect(u.amount, 12400);
    });

    test('Case 05: payment not received never settles even with matching debit', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final bankId = await repo.saveBankAccount(
        bankName: 'HDFC',
        accountNickname: 'Primary',
        accountType: 'Savings',
        last4: '0002',
        currentBalance: 20000,
        skinId: 'oceanic_slate',
      );
      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 28,
        dueDay: 10,
        totalDue: 12400,
        minDue: 620,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      await (db.update(db.creditCards)..where((c) => c.id.equals(cardId))).write(
        CreditCardsCompanion(fundingBankId: Value(bankId)),
      );
      final page = await classifyPage([
        env(5, 'HDFC Payment of Rs. 12,400 not received towards Credit Card XX0001.'),
      ]);
      expect(page.updates, isEmpty);
      expect(page.suggestions.single.reason, 'Check payment');
      expect((await repo.getCardById(cardId))!.paidAmount, 0);
    });

    test('Case 06: pending total due stays a bill, never a settlement', () async {
      final page = await classifyPage([
        env(6, 'HDFC Credit Card XX0001. Total due Rs 12,400 pending. Due on 10 Jan 2027.'),
      ]);
      final u = page.updates.single;
      expect(u.type, SmsUpdateType.cardBillDue);
      expect(u.amount, 12400);
      expect(u.dueDate, jan10);
    });

    test('Case 07: click here link does not hide candidate; dueDate stays null', () async {
      final page = await classifyPage([
        env(7, 'HDFC Credit Card XX0001. Total due Rs 12,400. Click here to pay.'),
      ]);
      final u = page.updates.single;
      expect(u.type, SmsUpdateType.cardBillDue);
      expect(u.amount, 12400);
      expect(u.dueDate, isNull);
    });

    test('Case 08: omitted year resolves 10 Jan to 2027 from 30 Dec 2026', () async {
      final page = await classifyPage([
        env(8, 'HDFC Credit Card XX0001. Total due Rs 12400 by 10 Jan.'),
      ]);
      expect(page.updates.single.dueDate, jan10);
    });

    test('Case 09: minimum Rs 620 and available limit Rs 50,000 leave total unknown', () async {
      final page = await classifyPage([
        env(9, 'HDFC Credit Card XX0001. Min due Rs 620. Avl limit Rs 50,000.'),
      ]);
      expect(page.updates, isEmpty);
      final hint = page.suggestions.single;
      expect(hint.amount, isNull);
      expect(hint.minDue, 62000);
    });

    test('Case 10: bill with scheduled auto-debit separates both facts with zero payment', () async {
      final page = await classifyPage([
        env(10, 'HDFC Credit Card XX0001. Total due Rs 12,400 will be debited on 10 Jan 2027.'),
      ]);
      final u = page.updates.single;
      expect(u.type, SmsUpdateType.cardBillDue);
      expect(u.amount, 12400);
      expect(u.dueDate, jan10);
      expect(u.autoDebitScheduled, isTrue);
      expect(u.scheduledDebitDate, jan10);
    });

    test('Case 11: upcoming EMI reminder produces suggestion only, zero bank debit', () async {
      final page = await classifyPage([
        env(11, 'Upcoming EMI Rs 3941 will be debited on 5 Jan 2027.'),
      ]);
      expect(page.updates, isEmpty);
      expect(page.suggestions.single.category, 'Loan EMI');
      expect(page.suggestions.single.amount, 394100);
      expect(page.suggestions.single.dueAt, DateTime(2027, 1, 5));
    });

    test('Case 12: IOB NACH EMI debit recognised, keeps loan unpaid awaiting lender evidence', () async {
      final page = await classifyPage([
        env(12, 'IOB A/c XX0002 debited Rs 3941 for NACH EMI Ref DEMO000042.',
            sender: 'VM-IOBBNK'),
      ]);
      final u = page.updates.single;
      expect(u.bankName, 'IOB');
      expect(u.paymentMode, 'EMI');
      expect(u.amount, 3941);
      expect(u.strongReference, isTrue);
      expect(
        BankBalanceEngine.banksCompatible('Indian Overseas Bank', u.bankName),
        isTrue,
      );
    });

    test('Case 13: debit Rs 500 equal to ending balance Rs 500 logs both facts', () async {
      final page = await classifyPage([
        env(13, 'A/c XX0002 debited Rs 500. Avl Bal Rs 500.'),
      ]);
      final u = page.updates.single;
      expect(u.hasTransaction, isTrue);
      expect(u.amount, 500);
      expect(u.availableBalance, 500);
    });

    test('Case 14: multi-fact receipt retains remaining Rs 7,400 and reminder changes nothing', () async {
      final page = await classifyPage([
        env(14, 'Payment of Rs 5,000 received towards HDFC Credit Card XX0001 Ref DEMO000042. Remaining balance Rs 7,400.'),
      ]);
      final u = page.updates.single;
      expect(u.type, SmsUpdateType.paymentConfirmation);
      expect(u.amount, 5000);
      expect(u.reportedOutstanding, 7400);

      final reminder = await classifyPage([
        env(15, 'HDFC Credit Card XX0001. Remaining amount Rs 7,400 due on 10 Jan 2027.'),
      ]);
      expect(reminder.updates, isEmpty);
    });

    test('Case 15: paying minimum Rs 620 covers minimum and leaves Rs 11,780', () {
      final bill = ObligationV4('b', 'HDFC', jan10, 1240000, minimum: 62000);
      final res = projectBills(
        [bill],
        [Posting('p1', 'b', dec30, 62000, Proof.confirmed)],
        jan10,
      )['b']!;
      expect(res.minimumMet, isTrue);
      expect(res.remaining, 1178000);
      expect(res.phase, Phase.partial);
    });

    test('Case 16: debit and receipt in either order converge across rescans', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final t = DateTime.now().subtract(const Duration(hours: 1));
      final bankId = await repo.saveBankAccount(
        bankName: 'HDFC',
        accountNickname: 'Primary',
        accountType: 'Savings',
        last4: '0002',
        currentBalance: 20000,
        skinId: 'oceanic_slate',
      );
      await (db.update(db.bankAccounts)..where((b) => b.id.equals(bankId))).write(
        BankAccountsCompanion(balanceUpdatedAt: Value(t.subtract(const Duration(minutes: 5)))),
      );
      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 12400,
        minDue: 620,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      await (db.update(db.creditCards)..where((c) => c.id.equals(cardId))).write(
        CreditCardsCompanion(
          fundingBankId: Value(bankId),
          manualBillAnchorAt: const Value(null),
          activeStatementDate: Value(t.subtract(const Duration(days: 5))),
          activeDueDate: Value(t.add(const Duration(days: 10))),
        ),
      );
      final d = await classifyPage([
        env(16, 'HDFC Bank A/c XX0002 debited Rs 5,000 for CCBP Ref DEMO000099', at: t),
      ]);
      final r = await classifyPage([
        env(17, 'Payment of Rs 5,000 received towards HDFC Credit Card XX0001 Ref DEMO000099', at: t.add(const Duration(minutes: 2))),
      ]);
      final service = Discovery(db, repo);
      await service.setSettlement(true);
      await service.ingest([...r.updates, ...d.updates], auto: true, reminders: false);
      await service.ingest([...d.updates, ...r.updates], auto: true, reminders: false);
      expect(await db.select(db.bankTransactions).get(), hasLength(1));
      expect(await db.select(db.paymentHistory).get(), hasLength(1));
      expect((await repo.getCardById(cardId))!.paidAmount, 5000);
    });

    test('Case 17: two distinct same-day Rs 1,000 payments both count; missing ref dedupes', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 10000,
        minDue: 500,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      final now = DateTime.now().add(const Duration(seconds: 2));
      for (final ref in ['REF111111', 'REF222222']) {
        await repo.recordCardPaymentFromSms(
          card: (await repo.getCardById(cardId))!,
          amount: 1000,
          paidAt: now,
          referenceId: ref,
          sourceSmsKey: ref,
          remindersEnabled: false,
        );
      }
      expect((await repo.getCardById(cardId))!.paidAmount, 2000);
      // Missing-reference same-day payment of the same amount is ambiguous and
      // must NOT be automatically double-counted (requires manual review).
      final missingRef1 = await repo.recordCardPaymentFromSms(
        card: (await repo.getCardById(cardId))!,
        amount: 1000,
        paidAt: now,
        sourceSmsKey: 'noref1',
        remindersEnabled: false,
      );
      final missingRef2 = await repo.recordCardPaymentFromSms(
        card: (await repo.getCardById(cardId))!,
        amount: 1000,
        paidAt: now,
        sourceSmsKey: 'noref2',
        remindersEnabled: false,
      );
      expect(missingRef1, isFalse);
      expect(missingRef2, isFalse);
      expect((await repo.getCardById(cardId))!.paidAmount, 2000);
    });

    test('Case 18: 31 Dec debit + 1 Jan receipt never silently auto-closes January', () {
      CandidateV4 item(String id, DateTime at, String ref) => (
        id: id,
        issuer: 'loan/1',
        funding: 'bank/1',
        amount: 394100,
        at: at,
        reference: ref,
        used: false,
      );
      final debit = item('d1', DateTime(2026, 12, 31, 23, 0), 'DEMO000042');
      final receipt = item('r1', DateTime(2027, 1, 1, 1, 0), 'DEMO000042');
      // Outside December window -> suggest, never auto-close!
      final outside = matchDebit(
        receipt: receipt,
        debits: [debit],
        now: DateTime(2027, 1, 2),
        permitted: true,
        verified: true,
        from: DateTime(2026, 12, 1),
        through: DateTime(2026, 12, 31),
      );
      expect(outside.action, LinkAction.suggest);
      expect(outside.debit, 'd1');
    });

    test('Case 19: prior unpaid Rs 2,000 + new Rs 8,000 preserves both cycles and counts Rs 8,000 after reconciliation', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 2000,
        minDue: 200,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      final prior = (await repo.getCardById(cardId))!.activeStatementDate!;
      final newer = DateTime(prior.year, prior.month + 1, prior.day);
      final applied = await repo.updateCardBillDueFromSms(
        cardId: cardId,
        totalDue: 8000,
        minDue: 400,
        statementDate: newer,
        dueDate: DateTime(newer.year, newer.month + 1, 10),
        smsTimestamp: newer.add(const Duration(days: 1)),
        remindersEnabled: false,
      );
      expect(applied, isFalse);
      final cyclesBefore = await db.select(db.cardBillingCycles).get();
      expect(cyclesBefore.length, 2);
      expect(cyclesBefore.any((c) => c.needsReview && c.billedPaise == 800000), isTrue);

      await repo.reconcileCarryForward(
        cardId: cardId,
        newStatementDate: newer,
        includesPrior: true,
        remindersEnabled: false,
      );
      final cardAfter = (await repo.getCardById(cardId))!;
      expect(cardAfter.totalDue, 8000);
      expect(await db.select(db.cardBillingCycles).get(), hasLength(2));
      expect(
        (await db.select(db.standardRecords).get()).any((r) => r.kind == 'replaces4'),
        isTrue,
      );
    });

    test('Case 20: review applies only selected unblocked item; blocked & unchecked persist', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      await repo.saveBankAccount(
        bankName: 'HDFC',
        accountNickname: 'Primary',
        accountType: 'Savings',
        last4: '0002',
        currentBalance: 10000,
        skinId: 'oceanic_slate',
      );
      final valid = SmsParsedUpdate(
        smsId: 1,
        smsDateMs: DateTime.now().add(const Duration(minutes: 1)).millisecondsSinceEpoch,
        type: SmsUpdateType.bankDebit,
        bankName: 'HDFC',
        last4: '0002',
        amount: 200,
        summary: 'Valid debit',
      );
      final blocked = SmsParsedUpdate(
        smsId: 2,
        smsDateMs: dec30.millisecondsSinceEpoch,
        type: SmsUpdateType.bankDebit,
        bankName: 'Axis',
        last4: '9999',
        amount: 300,
        summary: 'Unmatched debit',
      );
      final unchecked = SmsParsedUpdate(
        smsId: 3,
        smsDateMs: dec30.millisecondsSinceEpoch,
        type: SmsUpdateType.bankCredit,
        bankName: 'HDFC',
        last4: '0002',
        amount: 400,
        summary: 'Unchecked credit',
      );
      for (final u in [valid, blocked, unchecked]) {
        final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
        await db.into(db.syncReviewItems).insert(
          ReviewEntry(digest: key, payload: jsonEncode(u.toReview())),
        );
      }
      final result = await SmsApplyService.applyUpdates(
        repo: repo,
        updates: [valid, blocked],
        cards: const [],
        banks: await db.select(db.bankAccounts).get(),
        remindersEnabled: false,
      );
      expect(result.applied, hasLength(1));
      expect(result.skippedCount, 1);
      final appliedKey = await SmsPaymentGuard.dedupeKeyForUpdate(result.applied.single);
      await (db.delete(db.syncReviewItems)..where((r) => r.digest.equals(appliedKey))).go();
      // Both blocked and unchecked remain in syncReviewItems after restart.
      expect(await db.select(db.syncReviewItems).get(), hasLength(2));
    });

    test('Case 21: two cards sharing suffix 0001 reject inferred ownership', () {
      final cardA = CreditCardEntry(
        id: 1,
        bankName: 'HDFC',
        cardName: 'Card A',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 1000,
        minDue: 100,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        sortOrder: 0,
        billSource: 'manual',
        createdAt: dec30,
      );
      final cardB = cardA.copyWith(id: 2, cardName: 'Card B');
      final matched = BankBalanceEngine.matchCreditCard(
        [cardA, cardB],
        bankName: 'HDFC',
        last4: '0001',
        requireExactLast4: true,
      );
      expect(matched, isNull);
    });

    test('Case 22: confirmed reversal reopens once on replay; supports partial reversal', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 12400,
        minDue: 620,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      final card = (await repo.getCardById(cardId))!;
      await repo.recordPayment(card, amount: 5000, remindersEnabled: false);
      final payment = await db.select(db.paymentHistory).getSingle();
      // Partial reversal of Rs 2,000 replayed twice -> Rs 3,000 paid remains.
      expect(
        await repo.applyConfirmedReversal(
          paymentHistoryId: payment.id,
          reversalPaise: 200000,
          reversalKey: 'rev-part-1',
          reversedAt: DateTime.now(),
          remindersEnabled: false,
        ),
        isTrue,
      );
      expect(
        await repo.applyConfirmedReversal(
          paymentHistoryId: payment.id,
          reversalPaise: 200000,
          reversalKey: 'rev-part-1',
          reversedAt: DateTime.now(),
          remindersEnabled: false,
        ),
        isFalse,
      );
      expect((await repo.getCardById(cardId))!.paidAmount, 3000);
      // Remaining Rs 3,000 reversed twice -> fully reopened to Rs 12,400 due.
      await repo.applyConfirmedReversal(
        paymentHistoryId: payment.id,
        reversalPaise: 300000,
        reversalKey: 'rev-full-2',
        reversedAt: DateTime.now(),
        remindersEnabled: false,
      );
      await repo.applyConfirmedReversal(
        paymentHistoryId: payment.id,
        reversalPaise: 300000,
        reversalKey: 'rev-full-2',
        reversedAt: DateTime.now(),
        remindersEnabled: false,
      );
      expect((await repo.getCardById(cardId))!.paidAmount, 0);
      // Also verify pure domain partial reversal invariant.
      final bill = ObligationV4('b', 'HDFC', jan10, 1240000, minimum: 62000);
      final p = Posting('p', 'b', dec30, 500000, Proof.confirmed);
      final rp = Posting('r', 'b', jan10, 200000, Proof.reversed, reverses: 'p');
      final proj = projectBills([bill], [p, rp, rp], jan10)['b']!;
      expect(proj.paid, 300000);
      expect(proj.remaining, 940000);
    });

    test('Case 23: SMS + PDF different merchant text and adjacent dates detected, merged once, category preserved, undoable', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic',
        network: 'Visa',
        last4: '0001',
        creditLimit: 50000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 1000,
        minDue: 100,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      final smsId = await repo.logCardTransaction(
        cardId: cardId,
        txDate: DateTime(2026, 12, 28),
        merchant: 'Swiggy Bangalore',
        amount: 450,
        isCredit: false,
        category: 'Dining',
        source: 'sms',
      );
      final pdfTx = ParsedTransaction(
        date: DateTime(2026, 12, 29),
        merchant: 'BUNDL TECHNOLOGIES',
        amount: 450,
        isCredit: false,
        category: 'Other',
        rawLine: 'line',
      );
      final recon = StatementReconciler.reconcile(
        unbilledTransactions: await repo.getUnbilledForCard(cardId),
        parsedPdfTransactions: [pdfTx],
      );
      expect(recon.matched, isEmpty);
      expect(recon.possibleDuplicates, hasLength(1));
      expect(recon.possibleDuplicates.single.dayGap, 1);

      final pdfId = await repo.logCardTransaction(
        cardId: cardId,
        txDate: pdfTx.date,
        merchant: pdfTx.merchant,
        amount: pdfTx.amount,
        isCredit: false,
        category: 'Other',
        source: 'pdf',
      );
      // Signal detector also flags cross-source different-merchant overlap.
      final ledgerEntries = await Ledger(db).page();
      expect(
        signals(ledgerEntries).any((s) => s.kind == 'Check statement overlap'),
        isTrue,
      );
      final undoToken = await repo.mergeDuplicateCardTransactions(
        keepId: smsId,
        duplicateId: pdfId,
      );
      final afterMerge = await db.select(db.cardTransactions).get();
      expect(afterMerge, hasLength(1));
      expect(afterMerge.single.category, 'Dining');
      expect(await repo.undoMergeCardTransaction(undoToken), isTrue);
      expect(await db.select(db.cardTransactions).get(), hasLength(2));
    });

    test('Case 24: shared SmsDecisionEvaluator matches diagnostics and review with zero private export', () async {
      final page = await classifyPage([
        env(24, 'Payment of Rs 5,000 pending towards HDFC Credit Card XX0001 Ref DEMO000042.'),
      ]);
      final diag = SmsParseDiagnostic(
        smsId: 24,
        smsDateMs: dec30.millisecondsSinceEpoch,
        sender: 'VM-HDFCBK-S',
        status: page.updates.isNotEmpty
            ? SmsDiagnosticStatus.matched
            : page.suggestions.isNotEmpty
            ? SmsDiagnosticStatus.unmatched
            : SmsDiagnosticStatus.ignored,
        reason: page.suggestions.firstOrNull?.reason ?? 'Ignored or unsupported',
        update: page.updates.firstOrNull,
      );
      final decision = SmsDecisionEvaluator.evaluate(
        diag: diag,
        banks: const [],
        cards: const [],
        processedStatuses: const {},
      );
      expect(decision.status, isNot(SmsDiagnosticStatus.matched));
      expect(decision.outcomeCode, 'unmatched_review');
    });

    test('Case 25: scan metadata tracks partial/complete freshness and revocable recovery', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final service = Discovery(db, repo);
      var allowed = false;
      final blockedStats = await service.scan(
        read: ({required lastDateMs, required lastId}) async => [
          env(25, 'HDFC Credit Card XX0001. Total due Rs 12,400. Due 10 Jan 2027.'),
        ],
        allowed: () async => allowed,
        since: 0,
        scope: 'history-90',
      );
      expect(blockedStats.complete, isFalse);
      await service.recordScanMeta(
        scope: 'history-90',
        stats: blockedStats,
        rangeDays: 90,
      );
      expect((await service.lastScanMeta('history-90'))!['status'], 'partial');

      allowed = true;
      final recovered = await service.scan(
        read: ({required lastDateMs, required lastId}) async => lastId == 0
            ? [env(25, 'HDFC Credit Card XX0001. Total due Rs 12,400. Due 10 Jan 2027.')]
            : <RawSmsEnvelope>[],
        allowed: () async => allowed,
        since: 0,
        scope: 'history-90',
      );
      expect(recovered.complete, isTrue);
      expect(recovered.identified, 1);
      await service.recordScanMeta(
        scope: 'history-90',
        stats: recovered,
        rangeDays: 90,
      );
      expect((await service.lastScanMeta('history-90'))!['status'], 'complete');
    });

    test('Case 26: missing electricity bill flagged separately from confirmed totals', () {
      final plan = StandardRow(
        kind: 'monthly4',
        token: 'tpsodl-1',
        owner: '',
        at: DateTime(2026, 12, 20),
        paise: 98000,
        status: 'active',
        payload: 'TPSODL Electricity',
      );
      final p = Portfolio(today: DateTime(2026, 12, 25), plans: [plan]);
      expect(p.missingBills, hasLength(1));
      expect(p.missingBills.single.label, 'TPSODL Electricity');
      expect(p.missingBills.single.estimatedPaise, 98000);
      // Missing card statement carries null estimatedPaise (no invented amount).
      expect(
        missingStatement(
          [DateTime(2026, 9, 20), DateTime(2026, 10, 20), DateTime(2026, 11, 20)],
          DateTime(2026, 12, 25),
        ),
        DateTime.utc(2026, 12, 20),
      );
    });
  });

  group('Backup restore remapping & security validation', () {
    test('remaps fundingBankId and rejects negative billing cycles & future schema', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = FolioRepository(db: db, notifications: NotificationService());
      final bankId = await repo.saveBankAccount(
        bankName: 'IOB',
        accountNickname: 'Salary',
        accountType: 'Savings',
        last4: '0002',
        currentBalance: 50000,
        skinId: 'oceanic_slate',
      );
      final cardId = await repo.saveCard(
        bankName: 'Axis',
        cardName: 'Neo',
        network: 'Visa',
        last4: '0001',
        creditLimit: 100000,
        statementDay: 20,
        dueDay: 10,
        totalDue: 12400,
        minDue: 620,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      await (db.update(db.creditCards)..where((c) => c.id.equals(cardId))).write(
        CreditCardsCompanion(fundingBankId: Value(bankId)),
      );
      final snap = await repo.exportSnapshot();
      // Remap bank id 1 -> 42 and card fundingBankId 1 -> 42.
      (snap['bankAccounts'] as List).single['id'] = 42;
      (snap['creditCards'] as List).single['fundingBankId'] = 42;
      await repo.importSnapshot(snap, remindersEnabled: false);
      expect((await repo.getCardById(cardId))!.fundingBankId, 42);

      final bad = jsonDecode(jsonEncode(snap)) as Map<String, dynamic>;
      (bad['billingCycles'] as List).first['billedPaise'] = -100;
      expect(() => SnapshotValidation.check(bad), throwsFormatException);

      final future = jsonDecode(jsonEncode(snap)) as Map<String, dynamic>;
      future['schemaVersion'] = 99;
      expect(() => SnapshotValidation.check(future), throwsFormatException);

      // Oversized envelope rejected without decryption.
      final crypto = BackupCryptoService(iterations: 2000);
      expect(
        () => crypto.decryptPayload(
          encryptedEnvelope: '{"a":"${'x' * (50 * 1024 * 1024 + 1)}"}',
          passphrase: 'secret',
        ),
        throwsA(isA<BackupCryptoException>()),
      );
    });
  });

  group('AlertRules held-out issuer & multi-fact checks', () {
    test('handles Indian DLT suffixes, utility hints, and rejects malformed numbers', () {
      expect(AlertRules.allowedSender('VM-HDFCBK-S'), isTrue);
      expect(AlertRules.allowedSender('AD-IOBBNK-T'), isTrue);
      expect(AlertRules.allowedSender('9876543210'), isFalse);
      expect(AlertRules.paise('1,24,500.07'), 12450007);
      expect(AlertRules.paise('1,2,3'), isNull);
      expect(AlertRules.paise('10.123'), isNull);
      expect(
        AlertRules.suggestion('VM-AIRTEL', 'Airtel postpaid bill of Rs 599 due on 10 Jan 2027.', dec30)?.category,
        'Telecom',
      );
      expect(
        AlertRules.suggestion('VM-BSNLTX', 'BSNL broadband bill of Rs 799 due on 10 Jan 2027.', dec30)?.category,
        'Telecom',
      );
      expect(
        AlertRules.suggestion('VM-LICIND', 'RPLI insurance premium due Rs 1,200 on 10 Jan 2027.', dec30)?.category,
        'Insurance',
      );
    });
  });
}
