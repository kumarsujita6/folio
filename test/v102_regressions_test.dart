import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/network/network_policy_guard.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';
import 'package:folio/features/imap/imap_sync_service.dart';
import 'package:folio/features/sms/domain/sms_apply_service.dart';
import 'package:folio/features/sms/domain/sms_payment_guard.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/statements/parser/statement_parser.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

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

  test('account digits never identify a credit card payment', () async {
    final id = await addCard();
    await db
        .into(db.bankAccounts)
        .insert(
          BankAccountsCompanion.insert(
            bankName: 'HDFC',
            accountNickname: 'Synthetic',
            last4: '4821',
            currentBalance: const Value(8000),
            balanceUpdatedAt: Value(today.subtract(const Duration(days: 2))),
          ),
        );
    final card = (await repo.getCardById(id))!;
    SmsParseDiagnostic inspect(String text) => BankSmsParser.parseDiagnostic(
      id: 1,
      sender: 'VM-HDFCBK',
      body: text,
      dateMs: today.millisecondsSinceEpoch,
    );
    final debit = inspect(
      'Rs 5,000 debited from A/c xx4821 towards credit card bill',
    ).update!;
    expect(debit.type, SmsUpdateType.bankDebit);
    final batch = await SmsApplyService.applyUpdates(
      repo: repo,
      updates: [debit],
      cards: [card],
      banks: await db.select(db.bankAccounts).get(),
      remindersEnabled: false,
    );
    expect(batch.cardApplied, 0);
    expect(batch.bankApplied, 1);
    expect((await repo.getCardById(id))!.paidAmount, 0);
    for (final account in [
      'A/c xx4821',
      'Acct **4821',
      'Account ending 4821',
      'Account No. 4821',
    ]) {
      final diag = inspect(
        'Payment of Rs 5000 received towards credit card bill from $account',
      );
      expect(diag.status, SmsDiagnosticStatus.unmatched);
      expect(diag.reason, SmsSkipReasons.missingExactCardLast4);
      expect(diag.update!.last4, isNull);
      final guard = SmsPaymentGuard.evaluatePayment(
        update: diag.update!,
        dedupeKey: 'synthetic',
        cards: [card],
        processedStatuses: const {},
      );
      expect(guard.allowed, isFalse);
      expect(guard.skipReason, SmsSkipReasons.missingExactCardLast4);
    }
    for (final label in [
      'CC **1111',
      'Card No. XX1111',
      'Credit Card ending 1111',
    ]) {
      final update = inspect(
        'Payment of Rs 5000 received towards $label from A/c xx4821',
      ).update!;
      expect(update.type, SmsUpdateType.paymentConfirmation);
      expect(update.last4, '1111');
    }
  });

  test(
    'PDF matches only masked or labelled card tails, including filenames',
    () {
      final candidates = [
        for (final tail in ['2026', '4361', '1234', '4111'])
          CardMatchCandidate(
            id: int.parse(tail),
            last4: tail,
            bankName: 'HDFC',
            cardName: 'Synthetic',
          ),
      ];
      int? match(String text, {String? file}) => StatementParser.parse(
        extractedText: text,
        fileName: file,
        candidates: candidates,
      ).matchedCard?.cardId;
      const plain = 'HDFC Bank\nStatement Year 2026\nTotal Rs 4361\nRef-4361';
      expect(match(plain), isNull);
      expect(match('Reference Code XX4361'), isNull);
      expect(match(plain, file: '4111XXXXXXXX1234_test.pdf'), 1234);
      for (final format in [
        '4111XXXXXXXX1234',
        '4111 XXXX XXXX 1234',
        'XXXX-XXXX-XXXX-1234',
        '****1234',
        '\u2022\u2022\u2022\u2022 1234',
        'XX1234',
        'Card No: 1234',
        'Card Number 1234',
        'Card Ending 1234',
        'Ending with 1234',
        'Credit Card No. 4111 XXXX XXXX 1234',
      ]) {
        expect(match('$plain\n$format'), 1234, reason: format);
      }
    },
  );

  test('Undo and deleting C cannot count payments A and B again, including after restore', () async {
    final id = await addCard();
    Future<CreditCardEntry> current() async => (await repo.getCardById(id))!;
    final key = 'b' * 64;
    expect(
      await repo.recordCardPaymentFromSms(
        card: await current(),
        amount: 2000,
        paidAt: today,
        sourceSmsKey: key,
        remindersEnabled: false,
      ),
      isTrue,
    );
    await repo.toggleCardPaid(
      await current(),
      markPaid: true,
      remindersEnabled: false,
    );
    expect((await current()).isPaidThisCycle, isTrue);
    await repo.toggleCardPaid(
      await current(),
      markPaid: false,
      remindersEnabled: false,
    );
    expect((await current()).manualBillAnchorAt, isNotNull);
    expect((await current()).paidAmount, 0);
    expect((await repo.getProcessedSmsKeyStatuses())[key], 'reverted');
    expect(await repo.getCardPaymentEvents(), isEmpty);
    await repo.recordCardPartialPayment(
      await current(),
      amount: 900,
      remindersEnabled: false,
    );
    final active = await repo
        .watchPaymentHistory(entityType: 'card', entityId: id)
        .first;
    expect(active.single.amount, 900);
    expect(
      await repo.revertCardPayment(active.single.id, remindersEnabled: false),
      isTrue,
    );
    expect(
      await repo.revertCardPayment(active.single.id, remindersEnabled: false),
      isFalse,
    );
    expect((await current()).paidAmount, 0);
    expect((await current()).isPaidThisCycle, isFalse);
    expect(await repo.watchPaymentHistory().first, isEmpty);
    final snapshot = await repo.exportSnapshot();
    await repo.importSnapshot(snapshot, remindersEnabled: false);
    final history = await db.select(db.paymentHistory).get();
    expect(history, hasLength(3));
    expect(history.every((p) => p.isReverted), isTrue);
    final restored = await db.select(db.creditCards).getSingle();
    expect(
      BillingCycleUtils.paymentsForCurrentCycle(restored, history),
      isEmpty,
    );
  });

  Future<int> addStatement(
    int id,
    DateTime date,
    DateTime due,
    double amount,
  ) => db
      .into(db.statements)
      .insert(
        StatementsCompanion.insert(
          cardId: id,
          billingMonth: date.toIso8601String().substring(0, 7),
          statementDate: date,
          dueDate: due,
          totalDue: Value(amount),
        ),
      );

  for (final expired in [true, false]) {
    test(
      'delete active PDF skips prior cycle even if its due date has not passed (expired=$expired)',
      () async {
        final id = await addCard();
        await addStatement(
          id,
          cycle.previousStatementDate,
          expired ? today.subtract(const Duration(days: 1)) : today,
          3000,
        );
        final active = await addStatement(
          id,
          cycle.lastStatementDate,
          cycle.activeCycleDueDate,
          5000,
        );
        final result = await repo.deleteStatement(
          active,
          remindersEnabled: false,
        );
        expect(result.outcome, DeleteStatementOutcome.activeResetToSchedule);
        final reset = (await repo.getCardById(id))!;
        expect(reset.totalDue, 0);
        expect(reset.minDue, 0);
        expect(reset.billSource, 'none');
        expect(reset.activeStatementDate, cycle.lastStatementDate);
        expect(reset.activeDueDate, cycle.activeCycleDueDate);
        final archive = (await repo.getAllStatements()).single;
        expect(archive.totalDue, 3000);
        expect(
          BillingCycleUtils.resolveCardCycle(
            reset,
            latestStatement: archive,
          ).isOverdue,
          isFalse,
        );
      },
    );
  }

  test('delete active PDF restores a current alternative due today', () async {
    final id = await addCard();
    await addStatement(id, cycle.lastStatementDate, today, 3500);
    final active = await addStatement(
      id,
      cycle.lastStatementDate,
      cycle.activeCycleDueDate,
      5000,
    );
    final result = await repo.deleteStatement(active, remindersEnabled: false);
    expect(result.outcome, DeleteStatementOutcome.activeRestoredFromPrevious);
    expect((await repo.getCardById(id))!.totalDue, 3500);
  });

  test(
    'UID 42 and cursor are isolated by account, folder and UIDVALIDITY',
    () async {
      final validity = ImapSyncService.parseUidValidity(
        '* 2 EXISTS\r\n* OK [UIDVALIDITY 101] valid\r\n',
      );
      expect(validity, 101);
      expect(
        () => ImapSyncService.parseUidValidity('* OK [UIDNEXT 42]'),
        throwsA(isA<NetworkPolicyException>()),
      );
      Future<String> scope(
        String email, {
        int? generation,
        String folder = 'INBOX',
      }) => ImapSyncService.mailboxScope(
        host: 'imap.gmail.com',
        email: email,
        folder: folder,
        uidValidity: generation ?? validity,
      );
      const first = 'synthetic-a@example.invalid';
      final a = await scope(first);
      expect(a, matches(RegExp(r'^[a-f0-9]{64}$')));
      expect(await scope(' SYNTHETIC-A@example.invalid '), a);
      await repo.markImapUidProcessed(
        scopeHash: a,
        uid: 42,
        status: 'dismissed',
      );
      expect(await repo.getProcessedImapUids(scopeHash: a), {42});
      final storage = _Storage();
      var cursor = '42';
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => cursor);
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((i) async {
        cursor = i.namedArguments[#value] as String;
      });
      final settings = SettingsService(storage: storage);
      expect(await settings.readImapLastUid(a), 0);
      await settings.writeImapLastUid(a, 42);
      expect(await settings.readImapLastUid(a), 42);
      for (final other in [
        await scope('synthetic-b@example.invalid'),
        await scope(first, generation: 102),
        await scope(first, folder: 'Statements'),
      ]) {
        final pending = ImapSyncService.selectNewestTargetUids(
          [42],
          processedUids: await repo.getProcessedImapUids(scopeHash: other),
          lastUid: await settings.readImapLastUid(other),
        );
        expect(pending, [42]);
        await repo.markImapUidProcessed(
          scopeHash: other,
          uid: 42,
          status: 'imported',
        );
      }
      final snapshot = await repo.exportSnapshot();
      expect(snapshot['processedImapUids'].toString(), isNot(contains('@')));
      await repo.importSnapshot(snapshot, remindersEnabled: false);
      expect(await db.select(db.processedImapUids).get(), hasLength(4));
    },
  );
}
