import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/features/banks/domain/bank_balance_engine.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';
import 'package:folio/features/cards/screens/card_detail_screen.dart';
import 'package:folio/features/imap/imap_sync_service.dart';
import 'package:folio/features/sms/domain/sms_apply_service.dart';
import 'package:folio/features/sms/domain/sms_payment_guard.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:folio/features/statements/parser/card_matcher.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/statements/parser/statement_parser.dart';
import 'package:folio/features/statements/screens/statement_overview_screen.dart';
import 'package:folio/features/statements/widgets/statement_review_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class _InMemorySettingsService extends SettingsService {
  _InMemorySettingsService({this.autoApply = true});

  final bool autoApply;
  int _lastScanMs = 0;

  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.dark;
  @override
  Future<bool> readBiometricEnabled() async => false;
  @override
  Future<bool> readRemindersEnabled() async => false;
  @override
  Future<bool> readSmsSyncEnabled() async => true;
  @override
  Future<bool> readSmsAutoScanOnOpen() async => true;
  @override
  Future<bool> readSmsAutoApplyUpdates() async => autoApply;
  @override
  Future<bool> readImapEnabled() async => false;
  @override
  Future<String> readImapHost() async => SettingsService.defaultImapHost;
  @override
  Future<String?> readImapEmail() async => null;
  @override
  Future<String?> readImapAppPassword() async => null;
  @override
  Future<DateTime?> readImapLastSyncAt() async => null;
  @override
  Future<int> readLastSmsScanTimestamp() async => _lastScanMs;
  @override
  Future<void> writeLastSmsScanTimestamp(int timestampMs) async {
    if (timestampMs > _lastScanMs) _lastScanMs = timestampMs;
  }
}

class _FakePlatformChannelService extends PlatformChannelService {
  _FakePlatformChannelService({this.envelopes = const []});

  final List<RawSmsEnvelope> envelopes;

  @override
  Future<bool> getAllowScreenshots() async => false;
  @override
  Future<bool> hasSmsPermission() async => true;
  @override
  Future<List<RawSmsEnvelope>> readInboxSmsSince({
    required int lastDateMs,
    required int lastId,
  }) async {
    return envelopes
        .where(
          (e) =>
              e.dateMs > lastDateMs ||
              (e.dateMs == lastDateMs && e.id > lastId),
        )
        .toList();
  }
}

void main() {
  group('Part A: SMS Payment Guards & Manual Edit Protection (synthetic)', () {
    test(
      'pre-statement payment SMS is ignored and card remains Unpaid',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final repo = FolioRepository(
          db: db,
          notifications: NotificationService(),
        );

        final cardId = await db
            .into(db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                bankName: 'HDFC',
                cardName: 'Synthetic One',
                last4: '1111',
                statementDay: 20,
                dueDay: 7,
                totalDue: const Value(2896),
                activeStatementDate: Value(DateTime(2026, 12, 20)),
                activeDueDate: Value(DateTime(2027, 1, 7)),
                billSource: const Value('pdf'),
              ),
            );

        final preStmtSms = BankSmsParser.parse(
          id: 1,
          sender: 'VM-HDFCBK',
          body: 'Payment of Rs 2,896 received towards HDFC Credit Card xx1111 Ref 100000000001',
          dateMs: DateTime(2026, 12, 5, 10, 0).millisecondsSinceEpoch,
        )!;
        expect(preStmtSms.type, SmsUpdateType.paymentConfirmation);

        final card = (await repo.getCardById(cardId))!;
        final key = await SmsPaymentGuard.dedupeKeyForUpdate(preStmtSms);
        final guard = SmsPaymentGuard.evaluatePayment(
          update: preStmtSms,
          dedupeKey: key,
          cards: [card],
          processedStatuses: const {},
        );
        expect(guard.allowed, isFalse);
        expect(guard.skipReason, SmsSkipReasons.beforeStatementDate);

        await SmsApplyService.applyUpdates(
          repo: repo,
          updates: [preStmtSms],
          cards: [card],
          banks: const [],
          remindersEnabled: false,
        );

        final after = (await repo.getCardById(cardId))!;
        expect(after.isPaidThisCycle, isFalse);
        expect(after.totalDue - after.paidAmount, 2896.0);
      },
    );

    test('manual edit and Paid Undo survive repeated auto-scans with older SMS', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final repo = FolioRepository(
        db: db,
        notifications: NotificationService(),
      );
      final settings = _InMemorySettingsService(autoApply: true);

      final now = DateTime.now();
      final editAnchor = DateTime(now.year, now.month, now.day, 12, 0);
      final smsBeforeEdit = editAnchor.subtract(const Duration(minutes: 5));

      final cardId = await repo.saveCard(
        bankName: 'HDFC',
        cardName: 'Synthetic One',
        network: 'Visa',
        last4: '1111',
        creditLimit: 100000,
        statementDay: 1,
        dueDay: 20,
        totalDue: 2896,
        minDue: 200,
        paidAmount: 0,
        isPaidThisCycle: false,
        skinId: 'midnight_cyber',
        remindersEnabled: false,
      );
      // Pin manualBillAnchorAt explicitly to editAnchor and simulate active cycle.
      await (db.update(
        db.creditCards,
      )..where((t) => t.id.equals(cardId))).write(
        CreditCardsCompanion(
          activeStatementDate: Value(DateTime(now.year, now.month, 1)),
          activeDueDate: Value(DateTime(now.year, now.month, 20)),
          manualBillAnchorAt: Value(editAnchor),
        ),
      );

      final platform = _FakePlatformChannelService(
        envelopes: [
          RawSmsEnvelope(
            id: 50,
            sender: 'VM-HDFCBK',
            body: 'Payment of Rs 2,896 received towards HDFC Credit Card xx1111 Ref 200000000002',
            dateMs: smsBeforeEdit.millisecondsSinceEpoch,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsServiceProvider.overrideWithValue(settings),
          platformChannelProvider.overrideWithValue(platform),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
      );
      addTearDown(container.dispose);

      // Run auto-scan twice.
      final r1 = await container
          .read(pendingSmsUpdatesProvider.notifier)
          .scanInboxWithResult(forceManual: false);
      final r2 = await container
          .read(pendingSmsUpdatesProvider.notifier)
          .scanInboxWithResult(forceManual: false);

      expect(r1.pendingCount, 0);
      expect(r2.pendingCount, 0);
      expect(await settings.readLastSmsScanTimestamp(), greaterThan(0));

      final after = (await repo.getCardById(cardId))!;
      expect(after.isPaidThisCycle, isFalse);
      expect(after.paidAmount, 0.0);
      expect(after.totalDue - after.paidAmount, 2896.0);

      // Also verify Undo marks previously applied SMS payment key as reverted.
      final postAnchorSms = BankSmsParser.parse(
        id: 51,
        sender: 'VM-HDFCBK',
        body: 'Payment of Rs 2,896 received towards HDFC Credit Card xx1111 Ref 300000000003',
        dateMs: editAnchor.add(const Duration(hours: 2)).millisecondsSinceEpoch,
      )!;
      final key = await SmsPaymentGuard.dedupeKeyForUpdate(postAnchorSms);
      final recorded = await repo.recordCardPaymentFromSms(
        card: after,
        amount: postAnchorSms.amount,
        paidAt: postAnchorSms.txDate!,
        smsTimestamp: DateTime.fromMillisecondsSinceEpoch(
          postAnchorSms.smsDateMs,
        ),
        referenceId: postAnchorSms.referenceId,
        sourceSmsKey: key,
        remindersEnabled: false,
      );
      expect(recorded, isTrue);
      var paidCard = (await repo.getCardById(cardId))!;
      expect(paidCard.isPaidThisCycle, isTrue);

      await repo.toggleCardPaid(
        paidCard,
        markPaid: false,
        remindersEnabled: false,
      );
      final statuses = await repo.getProcessedSmsKeyStatuses();
      expect(statuses[key], 'reverted');

      final undoneCard = (await repo.getCardById(cardId))!;
      expect(undoneCard.isPaidThisCycle, isFalse);
      expect(undoneCard.paidAmount, 0.0);
      expect(undoneCard.manualBillAnchorAt, isNotNull);

      // Guard strictly reports 'Already reverted' for that key.
      final afterUndoGuard = SmsPaymentGuard.evaluatePayment(
        update: postAnchorSms,
        dedupeKey: key,
        cards: [undoneCard],
        processedStatuses: statuses,
      );
      expect(afterUndoGuard.allowed, isFalse);
      expect(afterUndoGuard.skipReason, SmsSkipReasons.alreadyReverted);
    });

    test('multi-card bank isolation requires exact last4 for CC payments', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final id1 = await db
          .into(db.creditCards)
          .insert(
            CreditCardsCompanion.insert(
              bankName: 'HDFC',
              cardName: 'Synthetic Alpha',
              last4: '1111',
              statementDay: 20,
              dueDay: 7,
              totalDue: const Value(2000),
              activeStatementDate: Value(DateTime(2026, 12, 20)),
            ),
          );
      await db
          .into(db.creditCards)
          .insert(
            CreditCardsCompanion.insert(
              bankName: 'HDFC',
              cardName: 'Synthetic Beta',
              last4: '2222',
              statementDay: 20,
              dueDay: 7,
              totalDue: const Value(3000),
              activeStatementDate: Value(DateTime(2026, 12, 20)),
            ),
          );
      final cards = await db.select(db.creditCards).get();

      // Exact last4 matches only card 1111.
      final matched = BankBalanceEngine.matchCreditCard(
        cards,
        bankName: 'HDFC',
        last4: '1111',
        requireExactLast4: true,
      );
      expect(matched?.id, id1);

      // Bank-only SMS without last4 matches NEITHER card.
      final noLast4Sms = BankSmsParser.parse(
        id: 60,
        sender: 'VM-HDFCBK',
        body:
            'Payment of Rs 2,000 received towards your HDFC Bank Credit Card.',
        dateMs: DateTime(2026, 12, 25, 10, 0).millisecondsSinceEpoch,
      )!;
      expect(noLast4Sms.type, SmsUpdateType.paymentConfirmation);
      expect(noLast4Sms.last4, isNull);

      final guardNoLast4 = SmsPaymentGuard.evaluatePayment(
        update: noLast4Sms,
        dedupeKey: await SmsPaymentGuard.dedupeKeyForUpdate(noLast4Sms),
        cards: cards,
        processedStatuses: const {},
      );
      expect(guardNoLast4.allowed, isFalse);
      expect(guardNoLast4.skipReason, SmsSkipReasons.missingExactCardLast4);
    });

    test('rejects refunds, cashback, rewards, reversals, EMI conversions, spends & mandates from CC Payment', () {
      final dateMs = DateTime(2026, 12, 25, 10, 0).millisecondsSinceEpoch;
      final falsePositives = [
        'Rs 9,040.71 credited to your Credit Card xx3333 as merchant refund',
        'Rs 500 cashback credited to your Credit Card xx3333',
        'Payment of Rs 1,200 reward voucher redeemed on Credit Card xx3333',
        'Payment of Rs 3,000 reversal credited to Credit Card xx3333',
        'EMI converted for Rs 12,000 on HDFC Credit Card xx3333',
        'Spent Rs 750 at CAFE on HDFC Credit Card xx3333',
        'Rs 2,500 debited from HDFC Credit Card xx3333 for purchase',
        'Payment of Rs 2,000 towards Credit Card xx3333 will be debited on 05 Jan',
        'Auto-debit scheduled for Credit Card xx3333 payment of Rs 2,000',
      ];

      for (final body in falsePositives) {
        final parsed = BankSmsParser.parse(
          id: body.hashCode,
          sender: 'VM-HDFCBK',
          body: body,
          dateMs: dateMs,
        );
        expect(
          parsed?.type == SmsUpdateType.paymentConfirmation,
          isFalse,
          reason: 'Should NOT classify as CC Payment: $body',
        );
      }

      // Refund is classified as cardSpend with isCredit: true (CC Refund).
      final refund = BankSmsParser.parse(
        id: 70,
        sender: 'VM-HDFCBK',
        body: 'Rs 9,040.71 credited to your Credit Card xx3333 as merchant refund',
        dateMs: dateMs,
      );
      expect(refund, isNotNull);
      expect(refund!.type, SmsUpdateType.cardSpend);
      expect(refund.isCredit, isTrue);
      expect(refund.displayTypeLabel, 'CC Refund');
    });

    test('valid post-statement payment SMS queues safely even when Auto-Apply is ON', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final settings = _InMemorySettingsService(autoApply: true);

      final cardId = await db
          .into(db.creditCards)
          .insert(
            CreditCardsCompanion.insert(
              bankName: 'HDFC',
              cardName: 'Synthetic One',
              last4: '1111',
              statementDay: 20,
              dueDay: 7,
              totalDue: const Value(2896),
              activeStatementDate: Value(DateTime(2026, 12, 20)),
              activeDueDate: Value(DateTime(2027, 1, 7)),
              billSource: const Value('pdf'),
              manualBillAnchorAt: Value(DateTime(2026, 12, 21, 9, 0)),
            ),
          );

      final platform = _FakePlatformChannelService(
        envelopes: [
          RawSmsEnvelope(
            id: 80,
            sender: 'VM-HDFCBK',
            body: 'Payment of Rs 2,896 received towards HDFC Credit Card xx1111 Ref 400000000004',
            dateMs: DateTime(2026, 12, 25, 11, 0).millisecondsSinceEpoch,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsServiceProvider.overrideWithValue(settings),
          platformChannelProvider.overrideWithValue(platform),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
      );
      addTearDown(container.dispose);

      final res = await container
          .read(pendingSmsUpdatesProvider.notifier)
          .scanInboxWithResult(forceManual: false);

      expect(res.pendingCount, 1);
      final pending = container.read(pendingSmsUpdatesProvider).updates;
      expect(pending.length, 1);
      expect(pending.single.type, SmsUpdateType.paymentConfirmation);

      // Card must NOT be silently flipped to Paid!
      final card = await (db.select(
        db.creditCards,
      )..where((t) => t.id.equals(cardId))).getSingle();
      expect(card.isPaidThisCycle, isFalse);
      expect(card.totalDue - card.paidAmount, 2896.0);
    });
  });

  group(
    'Part B & C: Historical PDF, Multi-Card Isolation, Statement Delete & UI',
    () {
      test('importing Nov 2026 PDF onto active Dec 2026 card archives without mutating active bill', () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final repo = FolioRepository(
          db: db,
          notifications: NotificationService(),
        );

        final cardId = await db
            .into(db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                bankName: 'ICICI',
                cardName: 'Synthetic Coral',
                last4: '1234',
                statementDay: 20,
                dueDay: 7,
                totalDue: const Value(4361),
                minDue: const Value(220),
                activeStatementDate: Value(DateTime(2026, 12, 20)),
                activeDueDate: Value(DateTime(2027, 1, 7)),
                billSource: const Value('pdf'),
              ),
            );

        final card = (await repo.getCardById(cardId))!;
        expect(
          BillingCycleUtils.isHistoricalStatement(
            parsedStatementDate: DateTime(2026, 11, 24),
            parsedDueDate: DateTime(2026, 12, 22),
            card: card,
            now: DateTime(2026, 12, 24),
          ),
          isTrue,
        );

        // Even without explicit archiveOnly: true, repository auto-protects newer cycle.
        await repo.saveParsedStatementAndUpdateCard(
          cardId: cardId,
          billingMonth: '2026-11',
          statementDate: DateTime(2026, 11, 24),
          dueDate: DateTime(2026, 12, 22),
          totalDue: 8813.65,
          minDue: 440,
          totalSpend: 8813.65,
          totalCredits: 0,
          totalFees: 0,
          transactions: [
            ParsedTransaction(
              date: DateTime(2026, 11, 15),
              merchant: 'OLD STORE',
              amount: 8813.65,
              isCredit: false,
              rawLine: 'line',
            ),
          ],
          remindersEnabled: false,
        );

        final stmts = await repo.getAllStatements();
        expect(stmts.length, 1);
        expect(stmts.single.billingMonth, '2026-11');

        final after = (await repo.getCardById(cardId))!;
        expect(after.totalDue, 4361.0);
        expect(after.minDue, 220.0);
        expect(after.activeStatementDate, DateTime(2026, 12, 20));
        expect(after.activeDueDate, DateTime(2027, 1, 7));

        final status = BillingCycleUtils.resolveCardCycle(
          after,
          now: DateTime(2026, 12, 24),
        );
        expect(status.isOverdue, isFalse);
      });

      test('multi-card bank PDF missing exact last4 stays unlinked in matcher and review sheet', () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        await db
            .into(db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                bankName: 'HDFC',
                cardName: 'Synthetic Alpha',
                last4: '1111',
                statementDay: 15,
                dueDay: 4,
              ),
            );
        await db
            .into(db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                bankName: 'HDFC',
                cardName: 'Synthetic Beta',
                last4: '2222',
                statementDay: 15,
                dueDay: 4,
              ),
            );

        const noLast4Pdf = '''
HDFC Bank Credit Card Statement
Statement Date: 20 Dec 2026
Payment Due Date: 07 Jan 2027
Total Amount Due: Rs. 5,400.00
Minimum Amount Due: Rs. 270.00
''';
        final match = CardAutoMatcher.match(
          text: noLast4Pdf,
          header: const ParsedStatementHeader(detectedBank: 'HDFC'),
          candidates: const [
            CardMatchCandidate(
              id: 1,
              bankName: 'HDFC',
              cardName: 'Synthetic Alpha',
              last4: '1111',
            ),
            CardMatchCandidate(
              id: 2,
              bankName: 'HDFC',
              cardName: 'Synthetic Beta',
              last4: '2222',
            ),
          ],
          fileName: 'statement_dec2026.pdf',
        );
        expect(match, isNull);

        final parsed = StatementParser.parse(
          extractedText: noLast4Pdf,
          fileName: 'statement_dec2026.pdf',
          candidates: const [
            CardMatchCandidate(
              id: 1,
              bankName: 'HDFC',
              cardName: 'Synthetic Alpha',
              last4: '1111',
            ),
            CardMatchCandidate(
              id: 2,
              bankName: 'HDFC',
              cardName: 'Synthetic Beta',
              last4: '2222',
            ),
          ],
        );
        expect(parsed.matchedCard, isNull);
        await db.close();
      });

      testWidgets(
        'StatementReviewSheet leaves card unlinked when last4 is missing and shows historical banner',
        (tester) async {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          await db
              .into(db.creditCards)
              .insert(
                CreditCardsCompanion.insert(
                  bankName: 'HDFC',
                  cardName: 'Synthetic Alpha',
                  last4: '1111',
                  statementDay: 20,
                  dueDay: 7,
                  totalDue: const Value(4361),
                  activeStatementDate: Value(DateTime(2026, 12, 20)),
                  activeDueDate: Value(DateTime(2027, 1, 7)),
                  billSource: const Value('pdf'),
                ),
              );
          await db
              .into(db.creditCards)
              .insert(
                CreditCardsCompanion.insert(
                  bankName: 'HDFC',
                  cardName: 'Synthetic Beta',
                  last4: '2222',
                  statementDay: 20,
                  dueDay: 7,
                ),
              );
          final cards = await db.select(db.creditCards).get();
          final parsed = StatementParser.parse(
            extractedText: '''
HDFC Bank Credit Card Statement
Statement Date: 24 Nov 2026
Payment Due Date: 22 Dec 2026
Total Amount Due: Rs. 8,813.65
Minimum Amount Due: Rs. 440.00
''',
            fileName: 'nov_statement.pdf',
          );

          final container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              settingsServiceProvider.overrideWithValue(
                _InMemorySettingsService(),
              ),
              notificationServiceProvider.overrideWithValue(
                NotificationService(),
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: FolioTheme.dark(),
                home: Scaffold(
                  body: StatementReviewSheet(
                    fileName: 'nov_statement.pdf',
                    result: parsed,
                    cards: cards,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Unlinked selector & disabled Save button.
          expect(find.text('Select a credit card'), findsOneWidget);
          final saveBtn = find.widgetWithText(
            FilledButton,
            'Save & Update Card',
          );
          expect(tester.widget<FilledButton>(saveBtn).onPressed, isNull);

          // Selecting card 1111 (active 20 Dec 2026) surfaces historical Archive Only banner.
          await tester.tap(find.byType(DropdownButtonFormField<int>));
          await tester.pumpAndSettle();
          await tester.tap(
            find.text('HDFC Synthetic Alpha (\u2022\u2022 1111)').last,
          );
          await tester.pumpAndSettle();

          expect(
            find.text(
              'Older statement detected \u2014 archive only (won\u2019t change current bill)',
            ),
            findsOneWidget,
          );
          expect(find.text('Also update current card due'), findsOneWidget);
          expect(find.text('Archive Statement'), findsOneWidget);

          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.pumpAndSettle();
          await db.close();
        },
      );

      test('deleting an active PDF statement removes rows and clears stale OVERDUE / reverts card', () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final repo = FolioRepository(
          db: db,
          notifications: NotificationService(),
        );

        final cardId = await db
            .into(db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                bankName: 'ICICI',
                cardName: 'Synthetic Coral',
                last4: '1234',
                statementDay: 20,
                dueDay: 7,
              ),
            );

        final stmtId = await repo.saveParsedStatementAndUpdateCard(
          cardId: cardId,
          billingMonth: '2026-11',
          statementDate: DateTime(2026, 11, 20),
          dueDate: DateTime(2026, 12, 7),
          totalDue: 8813.65,
          minDue: 440,
          totalSpend: 8813.65,
          totalCredits: 0,
          totalFees: 0,
          transactions: [
            ParsedTransaction(
              date: DateTime(2026, 11, 10),
              merchant: 'STORE X',
              amount: 8813.65,
              isCredit: false,
              rawLine: 'line',
            ),
          ],
          forceUpdateActiveCycle: true,
          remindersEnabled: false,
        );

        final delResult = await repo.deleteStatement(
          stmtId,
          remindersEnabled: false,
        );
        expect(delResult.outcome, DeleteStatementOutcome.activeResetToSchedule);
        expect(await repo.getAllStatements(), isEmpty);
        expect(await repo.getAllStatementTransactions(), isEmpty);
        expect(await repo.getUnbilledForCard(cardId), isEmpty);

        final reverted = (await repo.getCardById(cardId))!;
        expect(reverted.totalDue, 0.0);
        expect(reverted.minDue, 0.0);
        expect(reverted.billSource, 'none');
        final status = BillingCycleUtils.resolveCardCycle(reverted);
        expect(status.isOverdue, isFalse);
      });

      test('IMAP newest-first selection skips persisted UIDs and caps lookback batch', () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final repo = FolioRepository(
          db: db,
          notifications: NotificationService(),
        );

        final scope = await ImapSyncService.mailboxScope(
          host: 'imap.gmail.com',
          email: 'inbox@example.invalid',
          uidValidity: 1,
        );
        await repo.markImapUidProcessed(
          scopeHash: scope,
          uid: 105,
          status: 'imported',
        );
        await repo.markImapUidProcessed(
          scopeHash: scope,
          uid: 103,
          status: 'dismissed',
        );
        final processed = await repo.getProcessedImapUids(scopeHash: scope);
        expect(processed, containsAll([105, 103]));

        final selected = ImapSyncService.selectNewestTargetUids(
          [101, 102, 103, 104, 105, 106],
          processedUids: processed,
          lastUid: 101,
          maxMessages: 2,
        );
        // Descending newest-first, skipping processed 105 & 103 and <= lastUid 101.
        expect(selected, [106, 104]);
      });

      testWidgets(
        'StatementOverviewScreen shows card last4 & year in header without overflow at 360dp',
        (tester) async {
          tester.view.physicalSize = const Size(360, 740);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final db = AppDatabase.forTesting(NativeDatabase.memory());
          final cardId = await db
              .into(db.creditCards)
              .insert(
                CreditCardsCompanion.insert(
                  bankName: 'HDFC',
                  cardName: 'Synthetic Card',
                  last4: '1234',
                  statementDay: 20,
                  dueDay: 7,
                  totalDue: const Value(8813.65),
                ),
              );
          final stmtId = await db
              .into(db.statements)
              .insert(
                StatementsCompanion.insert(
                  cardId: cardId,
                  billingMonth: '2026-11',
                  statementDate: DateTime(2026, 11, 24),
                  dueDate: DateTime(2026, 12, 22),
                  totalDue: const Value(8813.65),
                  minDue: const Value(440),
                  totalSpend: const Value(8813.65),
                ),
              );

          final container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              settingsServiceProvider.overrideWithValue(
                _InMemorySettingsService(),
              ),
              notificationServiceProvider.overrideWithValue(
                NotificationService(),
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: FolioTheme.dark(),
                home: StatementOverviewScreen(
                  statementId: stmtId,
                  cardId: cardId,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Nov 2026 \u00B7 HDFC \u2022\u2022 1234'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.pumpAndSettle();
          await db.close();
        },
      );

      testWidgets(
        'CardDetailScreen renders non-clipping STATEMENT DATE pill and Payments This Cycle revert',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final db = AppDatabase.forTesting(NativeDatabase.memory());
          final cardId = await db
              .into(db.creditCards)
              .insert(
                CreditCardsCompanion.insert(
                  bankName: 'HDFC',
                  cardName: 'Synthetic Card',
                  last4: '1234',
                  statementDay: 20,
                  dueDay: 7,
                  totalDue: const Value(2896),
                  paidAmount: const Value(2896),
                  isPaidThisCycle: const Value(true),
                  activeStatementDate: Value(DateTime(2026, 12, 20)),
                  activeDueDate: Value(DateTime(2027, 1, 7)),
                  billSource: const Value('pdf'),
                ),
              );
          await db
              .into(db.processedSmsKeys)
              .insert(
                ProcessedSmsKeysCompanion.insert(
                  dedupeKey: 'deadbeef01',
                  cardId: Value(cardId),
                  cycleDate: Value(DateTime(2026, 12, 20)),
                  status: 'applied',
                ),
              );
          await db
              .into(db.paymentHistory)
              .insert(
                PaymentHistoryCompanion.insert(
                  entityType: 'card',
                  entityId: cardId,
                  amount: 2896,
                  paidAt: Value(DateTime(2026, 12, 23)),
                  note: const Value('Confirmed via on-device SMS sync'),
                  sourceSmsKey: const Value('deadbeef01'),
                ),
              );

          final container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              settingsServiceProvider.overrideWithValue(
                _InMemorySettingsService(),
              ),
              notificationServiceProvider.overrideWithValue(
                NotificationService(),
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: FolioTheme.dark(),
                home: CardDetailScreen(cardId: cardId),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('STATEMENT DATE'), findsOneWidget);
          expect(find.text('PDF'), findsWidgets);
          expect(find.text('PAYMENTS THIS CYCLE'), findsOneWidget);
          expect(find.text('SMS'), findsOneWidget);

          final revertBtn = find.byTooltip('Revert payment');
          await tester.ensureVisible(revertBtn);
          await tester.tap(revertBtn);
          await tester.pumpAndSettle();

          final after = await (db.select(
            db.creditCards,
          )..where((t) => t.id.equals(cardId))).getSingle();
          expect(after.isPaidThisCycle, isFalse);
          expect(after.paidAmount, 0.0);
          expect(after.manualBillAnchorAt, isNotNull);

          final keys = await db.select(db.processedSmsKeys).get();
          expect(keys.single.status, 'reverted');
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.pumpAndSettle();
          await db.close();
        },
      );
    },
  );

  for (final version in [6, 7, 8, 9]) {
    test('Drift v$version -> v10 preserves all financial tables', () async {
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
          active_statement_date INTEGER,
          active_due_date INTEGER,
          bill_source TEXT NOT NULL DEFAULT 'none',
          last_paid_cycle_date INTEGER,
          created_at INTEGER NOT NULL DEFAULT 1766000000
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
          balance_updated_at INTEGER NOT NULL DEFAULT 1766000000,
          last_balance_source TEXT NOT NULL DEFAULT 'manual',
          skin_id TEXT NOT NULL DEFAULT 'oceanic_slate',
          updated_at INTEGER NOT NULL DEFAULT 1766000000
        );
      ''');
      rawDb.execute('''
        CREATE TABLE bank_transactions (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          account_id INTEGER NOT NULL REFERENCES bank_accounts (id) ON DELETE CASCADE,
          tx_date INTEGER NOT NULL,
          amount REAL NOT NULL,
          direction TEXT NOT NULL,
          counterparty TEXT NOT NULL DEFAULT '',
          payment_mode TEXT NOT NULL DEFAULT 'OTHER',
          reference_id TEXT,
          balance_after REAL,
          source TEXT NOT NULL DEFAULT 'sms',
          transfer_tag TEXT,
          dedupe_key TEXT NOT NULL UNIQUE,
          created_at INTEGER NOT NULL DEFAULT 1766000000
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
          created_at INTEGER NOT NULL DEFAULT 1766000000
        );
      ''');
      rawDb.execute('''
        CREATE TABLE payment_history (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          entity_type TEXT NOT NULL,
          entity_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          paid_at INTEGER NOT NULL DEFAULT 1766000000,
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
          parsed_at INTEGER NOT NULL DEFAULT 1766000000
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
          created_at INTEGER NOT NULL DEFAULT 1766000000
        );
      ''');
      rawDb.execute('''
        CREATE TABLE sms_sync_checkpoints (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          last_sms_date_ms INTEGER NOT NULL DEFAULT 0,
          last_sms_id INTEGER NOT NULL DEFAULT 0,
          updated_at INTEGER NOT NULL DEFAULT 1766000000
        );
      ''');

      rawDb.execute('''
        INSERT INTO bank_accounts (bank_name, account_nickname, last4, current_balance)
        VALUES ('HDFC Bank', 'Primary', '4821', 90000);
      ''');
      rawDb.execute('''
        INSERT INTO credit_cards (bank_name, card_name, last4, statement_day, due_day, total_due, active_statement_date, active_due_date, bill_source)
        VALUES ('HDFC', 'Synthetic Card', '1111', 20, 7, 2896, 1766188800, 1767744000, 'pdf');
      ''');
      rawDb.execute('''
        INSERT INTO loans (lender_name, loan_name, emi_amount, emi_day, total_emis, linked_bank_account_id)
        VALUES ('SBI', 'Home Loan', 25000, 5, 120, 1);
      ''');
      rawDb.execute('''
        INSERT INTO statements (card_id, billing_month, statement_date, due_date, total_due, total_spend)
        VALUES (1, '2026-12', 1766188800, 1767744000, 2896, 2896);
      ''');
      rawDb.execute('''
        INSERT INTO statement_transactions (statement_id, card_id, tx_date, merchant, amount)
        VALUES (1, 1, 1766102400, 'TEST SHOP', 2896);
      ''');
      rawDb.execute('''
        INSERT INTO payment_history (entity_type, entity_id, amount, note)
        VALUES ('card', 1, 500, 'Manual partial');
      ''');
      if (version >= 7) {
        rawDb.execute('''
          ALTER TABLE credit_cards ADD COLUMN manual_bill_anchor_at INTEGER;
          ALTER TABLE payment_history ADD COLUMN source_sms_key TEXT;
          CREATE TABLE processed_sms_keys (
            id INTEGER PRIMARY KEY, dedupe_key TEXT NOT NULL UNIQUE,
            card_id INTEGER, cycle_date INTEGER, status TEXT NOT NULL,
            sms_date_ms INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0
          );
          CREATE TABLE processed_imap_uids (
            id INTEGER PRIMARY KEY, host TEXT NOT NULL, uid INTEGER NOT NULL,
            status TEXT NOT NULL, processed_at INTEGER NOT NULL, UNIQUE(host, uid)
          );
          INSERT INTO processed_imap_uids VALUES (1, 'imap.gmail.com', 42, 'dismissed', 0);
          INSERT INTO processed_sms_keys (dedupe_key, card_id, status)
            VALUES ('synthetic-key', 1, 'reverted');
          INSERT INTO payment_history (entity_type, entity_id, amount, source_sms_key)
            VALUES ('card', 1, 300, 'synthetic-key');
        ''');
      }
      if (version >= 8) {
        rawDb.execute('''
          ALTER TABLE payment_history ADD COLUMN is_reverted INTEGER NOT NULL DEFAULT 0;
          UPDATE payment_history SET is_reverted=1 WHERE source_sms_key IS NOT NULL;
          DROP TABLE processed_imap_uids;
          CREATE TABLE processed_imap_uids (
            id INTEGER PRIMARY KEY, scope_hash TEXT NOT NULL, uid INTEGER NOT NULL,
            status TEXT NOT NULL, processed_at INTEGER NOT NULL DEFAULT 0, UNIQUE(scope_hash, uid)
          );
          INSERT INTO processed_imap_uids VALUES (1, '${'b' * 64}', 77, 'dismissed', 0);
        ''');
      }
      if (version == 9) {
        rawDb.execute('''
       ALTER TABLE payment_history ADD COLUMN cycle_at INTEGER;
       ALTER TABLE payment_history ADD COLUMN bank_tx_id INTEGER;
       ALTER TABLE loans ADD COLUMN paid_month INTEGER;
       ALTER TABLE statements ADD COLUMN fingerprint TEXT;
       ALTER TABLE statements ADD COLUMN archived INTEGER DEFAULT 0;
       ALTER TABLE card_transactions ADD COLUMN event_key TEXT;
       CREATE TABLE card_billing_cycles(card_id INTEGER,statement_date INTEGER,due_date INTEGER,billed_paise INTEGER,minimum_paise INTEGER,source TEXT,needs_review INTEGER,PRIMARY KEY(card_id,statement_date));
       INSERT INTO card_billing_cycles VALUES(1,1,2,289600,10000,'manual',0);
       CREATE TABLE sync_review_items(digest TEXT PRIMARY KEY,payload TEXT);
       UPDATE bank_accounts SET current_balance=90000.005;
       ''');
      }
      rawDb.execute('PRAGMA user_version = $version;');

      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      // All v6 data intact.
      final card = (await db.select(db.creditCards).get()).single;
      expect(card.last4, '1111');
      expect(card.totalDue, 2896.0);
      expect(card.manualBillAnchorAt, isNull);
      expect(
        (await db.select(db.bankAccounts).get()).single.currentBalance,
        version == 9 ? 90000.01 : 90000,
      );
      if (version == 9) {
        expect(
          (await db.select(db.cardBillingCycles).getSingle()).billedPaise,
          289600,
        );
        expect(
          (await db
                  .customSelect('SELECT current_balance FROM bank_accounts')
                  .getSingle())
              .read<int>('current_balance'),
          9000001,
        );
      }
      expect((await db.select(db.loans).get()).single.loanName, 'Home Loan');
      expect(
        (await db.select(db.statements).get()).single.billingMonth,
        '2026-12',
      );
      expect(
        (await db.select(db.statementTransactions).get()).single.merchant,
        'TEST SHOP',
      );

      final history = await db.select(db.paymentHistory).get();
      final ph = history.singleWhere((p) => p.sourceSmsKey == null);
      expect(ph.isReverted, isFalse);
      if (version >= 7) {
        final undone = history.singleWhere(
          (p) => p.sourceSmsKey == 'synthetic-key',
        );
        expect(undone.amount, 300);
        expect(undone.isReverted, isTrue);
      }
      final uids = await db.select(db.processedImapUids).get();
      expect(uids.map((e) => e.uid), version >= 8 ? [77] : isEmpty);
      expect(
        (await db.select(db.cardBillingCycles).getSingle()).billedPaise,
        289600,
      );
      expect(await db.select(db.syncReviewItems).get(), isEmpty);
      expect(ph.amount, 500.0);
      expect(ph.sourceSmsKey, isNull);

      // New v7 tables accept inserts & enforce uniqueness.
      await db
          .into(db.processedSmsKeys)
          .insert(
            ProcessedSmsKeysCompanion.insert(
              dedupeKey: 'abc123',
              cardId: Value(card.id),
              status: 'reverted',
            ),
          );
      expect(
        () => db
            .into(db.processedSmsKeys)
            .insert(
              ProcessedSmsKeysCompanion.insert(
                dedupeKey: 'abc123',
                status: 'applied',
              ),
            ),
        throwsA(anything),
      );

      await db
          .into(db.processedImapUids)
          .insert(
            ProcessedImapUidsCompanion.insert(
              scopeHash: 'a' * 64,
              uid: 42,
              status: 'imported',
            ),
          );
      expect(
        () => db
            .into(db.processedImapUids)
            .insert(
              ProcessedImapUidsCompanion.insert(
                scopeHash: 'a' * 64,
                uid: 42,
                status: 'dismissed',
              ),
            ),
        throwsA(anything),
      );
    });
  }
}
