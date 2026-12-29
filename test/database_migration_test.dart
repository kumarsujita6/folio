import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/backup_crypto_service.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  group('AppDatabase migration v1 -> v2', () {
    test('upgrades existing v1 database without losing data and enables statements', () async {
      // 1. Seed a genuine Phase 1 (v1) SQLite database without pdf_password,
      //    statements, or statement_transactions.
      final rawDb = sql.sqlite3.openInMemory();
      rawDb.execute('''
        CREATE TABLE credit_cards (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          bank_name TEXT NOT NULL,
          card_name TEXT NOT NULL,
          network TEXT NOT NULL DEFAULT 'Visa',
          last4 TEXT NOT NULL,
          credit_limit REAL NOT NULL DEFAULT 0,
          statement_day INTEGER NOT NULL,
          due_day INTEGER NOT NULL,
          total_due REAL NOT NULL DEFAULT 0,
          min_due REAL NOT NULL DEFAULT 0,
          paid_amount REAL NOT NULL DEFAULT 0,
          is_paid_this_cycle INTEGER NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'midnight_cyber',
          sort_order INTEGER NOT NULL DEFAULT 0,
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
          updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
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
        INSERT INTO credit_cards (bank_name, card_name, network, last4, credit_limit, statement_day, due_day, total_due, min_due)
        VALUES ('HDFC', 'Infinia Reserve', 'Visa', '4682', 800000, 15, 4, 48250, 2410);
      ''');
      rawDb.execute('PRAGMA user_version = 1;');

      // 2. Open with Drift latest executor over the same in-memory v1 database.
      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      // 3. Existing row preserved with nullable pdfPassword = null.
      final cards = await db.select(db.creditCards).get();
      expect(cards.length, 1);
      final card = cards.single;
      expect(card.bankName, 'HDFC');
      expect(card.last4, '4682');
      expect(card.totalDue, 48250.0);
      expect(card.pdfPassword, isNull);

      // 4. Encrypted pdfPassword column works.
      await (db.update(db.creditCards)..where((t) => t.id.equals(card.id)))
          .write(const CreditCardsCompanion(pdfPassword: Value('AMIT1408')));
      final updatedCard = await (db.select(
        db.creditCards,
      )..where((t) => t.id.equals(card.id))).getSingle();
      expect(updatedCard.pdfPassword, 'AMIT1408');

      // 5. New statements & statement_transactions tables work with FK cascade.
      final stmtId = await db
          .into(db.statements)
          .insert(
            StatementsCompanion.insert(
              cardId: card.id,
              billingMonth: '2026-12',
              statementDate: DateTime(2026, 12, 15),
              dueDate: DateTime(2027, 1, 4),
              totalDue: const Value(48250),
              minDue: const Value(2410),
              totalSpend: const Value(48250),
              totalCredits: const Value(0),
              totalFees: const Value(520),
            ),
          );
      await db
          .into(db.statementTransactions)
          .insert(
            StatementTransactionsCompanion.insert(
              statementId: stmtId,
              cardId: card.id,
              txDate: DateTime(2026, 12, 14),
              merchant: 'FOREX MARKUP FEE',
              amount: 520,
              category: const Value('Fees & Interest'),
              isFlaggedFee: const Value(true),
              flagReason: const Value('Forex markup charge'),
            ),
          );

      expect((await db.select(db.statements).get()).length, 1);
      expect((await db.select(db.statementTransactions).get()).length, 1);

      // Deleting the statement cascades to its transactions.
      await (db.delete(db.statements)..where((t) => t.id.equals(stmtId))).go();
      expect((await db.select(db.statementTransactions).get()), isEmpty);
    });
  });

  group('AppDatabase migration v4 -> v5 & legacy backup compatibility', () {
    test(
      'drops ai_messages on upgrade with zero data loss across all tables',
      () async {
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
          updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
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
        CREATE TABLE ai_messages (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          role TEXT NOT NULL,
          content TEXT NOT NULL,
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
        INSERT INTO bank_accounts (bank_name, account_nickname, last4, current_balance)
        VALUES ('ICICI', 'Salary', '9034', 125000);
      ''');
        rawDb.execute('''
        INSERT INTO credit_cards (bank_name, card_name, network, last4, credit_limit, statement_day, due_day, total_due, pdf_password)
        VALUES ('HDFC', 'Millennia', 'Visa', '4682', 89000, 19, 8, 2896, 'TEST1234');
      ''');
        rawDb.execute('''
        INSERT INTO loans (lender_name, loan_name, emi_amount, emi_day, total_emis, paid_emis, linked_bank_account_id)
        VALUES ('SBI', 'Car Loan', 15000, 5, 60, 12, 1);
      ''');
        rawDb.execute('''
        INSERT INTO statements (card_id, billing_month, statement_date, due_date, total_due, total_spend)
        VALUES (1, '2026-12', 1766102400, 1767830400, 2896, 2896);
      ''');
        rawDb.execute('''
        INSERT INTO statement_transactions (statement_id, card_id, tx_date, merchant, amount)
        VALUES (1, 1, 1766102400, 'AMAZON', 1346);
      ''');
        rawDb.execute('''
        INSERT INTO card_transactions (card_id, statement_id, tx_date, merchant, amount, source)
        VALUES (1, NULL, 1766200000, 'SWIGGY', 450, 'sms');
      ''');
        rawDb.execute('''
        INSERT INTO sms_sync_checkpoints (last_sms_date_ms, last_sms_id)
        VALUES (1766200000000, 77);
      ''');
        rawDb.execute('''
        INSERT INTO ai_messages (role, content) VALUES ('user', 'old chat'), ('model', 'old reply');
      ''');
        rawDb.execute('PRAGMA user_version = 4;');

        final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));
        addTearDown(() async => db.close());

        final tables = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'ai_messages';",
            )
            .get();
        expect(tables, isEmpty);

        expect(
          (await db.select(db.creditCards).get()).single.cardName,
          'Millennia',
        );
        expect(
          (await db.select(db.bankAccounts).get()).single.currentBalance,
          125000,
        );
        expect((await db.select(db.loans).get()).single.loanName, 'Car Loan');
        expect((await db.select(db.statements).get()).length, 1);
        expect(
          (await db.select(db.statementTransactions).get()).single.merchant,
          'AMAZON',
        );
        expect(
          (await db.select(db.cardTransactions).get()).single.merchant,
          'SWIGGY',
        );
        expect(
          (await db.select(db.smsSyncCheckpoints).get()).single.lastSmsId,
          77,
        );
      },
    );

    test(
      'export omits AI fields and encrypted restore ignores legacy AI keys',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final repo = FolioRepository(
          db: db,
          notifications: NotificationService(),
        );
        final crypto = BackupCryptoService(iterations: 2000);

        await repo.saveCard(
          bankName: 'HDFC',
          cardName: 'Regalia Gold',
          network: 'Visa',
          last4: '4321',
          creditLimit: 300000,
          statementDay: 15,
          dueDay: 4,
          totalDue: 12000,
          minDue: 600,
          paidAmount: 0,
          isPaidThisCycle: false,
          skinId: 'midnight_cyber',
          remindersEnabled: false,
        );

        final exported = await repo.exportSnapshot();
        expect(exported['schemaVersion'], 10);
        expect(exported.containsKey('aiMessages'), isFalse);
        expect(exported.containsKey('aiSettings'), isFalse);
        expect(exported.containsKey('geminiApiKey'), isFalse);

        // Simulate an older .folio backup carrying retired AI keys.
        final legacyPayload = Map<String, dynamic>.from(exported)
          ..['schemaVersion'] = 4
          ..['aiEnabled'] = true
          ..['geminiApiKey'] = 'AIzaLegacyKey'
          ..['geminiModel'] = 'gemini-2.5-flash'
          ..['persistAiChat'] = true
          ..['aiMessages'] = [
            {'role': 'user', 'content': 'legacy question'},
          ];

        final envelope = await crypto.encryptPayload(
          payload: legacyPayload,
          passphrase: 'backup-passphrase-123',
        );
        final decrypted = await crypto.decryptPayload(
          encryptedEnvelope: envelope,
          passphrase: 'backup-passphrase-123',
        );

        await repo.clearAllData();
        await repo.importSnapshot(decrypted, remindersEnabled: false);

        final restoredCards = await db.select(db.creditCards).get();
        expect(restoredCards.length, 1);
        expect(restoredCards.single.cardName, 'Regalia Gold');
        expect(restoredCards.single.last4, '4321');
      },
    );
  });

  group('SettingsService.cleanupLegacyAiSecrets', () {
    test('deletes all retired AI Keystore keys once and skips on subsequent launches', () async {
      final storage = _MockSecureStorage();
      when(() => storage.read(key: 'folio_legacy_ai_cleaned_v1'))
          .thenAnswer((_) async => null);
      for (final key in SettingsService.legacyAiKeys) {
        when(() => storage.delete(key: key)).thenAnswer((_) async {});
      }
      when(
        () => storage.write(key: 'folio_legacy_ai_cleaned_v1', value: 'true'),
      ).thenAnswer((_) async {});

      final service = SettingsService(storage: storage);
      await service.cleanupLegacyAiSecrets();

      for (final key in SettingsService.legacyAiKeys) {
        verify(() => storage.delete(key: key)).called(1);
      }
      verify(
        () => storage.write(key: 'folio_legacy_ai_cleaned_v1', value: 'true'),
      ).called(1);

      // Second launch sees marker and does zero deletes.
      reset(storage);
      when(() => storage.read(key: 'folio_legacy_ai_cleaned_v1'))
          .thenAnswer((_) async => 'true');
      await service.cleanupLegacyAiSecrets();
      verifyNever(() => storage.delete(key: any(named: 'key')));
    });
  });
}
