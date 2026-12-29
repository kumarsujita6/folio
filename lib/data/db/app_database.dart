import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db_key_manager.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Encrypted local SQLite vault powered by Drift + SQLCipher (AES-256).
@DriftDatabase(
  tables: [
    CreditCards,
    BankAccounts,
    BankTransactions,
    Loans,
    PaymentHistory,
    Statements,
    StatementTransactions,
    CardTransactions,
    SmsSyncCheckpoints,
    ProcessedSmsKeys,
    ProcessedImapUids,
    CardBillingCycles,
    SyncReviewItems,
    StandardRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase.forTesting(super.executor);

  AppDatabase._(super.executor);

  /// Opens (or initializes) the AES-256 encrypted local vault file.
  static Future<AppDatabase> openEncrypted({
    DbKeyManager? keyManager,
    String profile = 'personal',
  }) async {
    if (!const {'personal', 'family', 'business'}.contains(profile)) {
      throw ArgumentError('Unknown profile');
    }
    final manager = keyManager ?? DbKeyManager();

    final dir = await getApplicationDocumentsDirectory();
    final dbFile = File(
      p.join(
        dir.path,
        profile == 'personal' ? 'folio_vault.db' : 'folio_$profile.db',
      ),
    );

    final hexKey = await manager.getOrCreateHexKey(
      existingVault: await dbFile.exists(),
    );
    final executor = NativeDatabase.createInBackground(
      dbFile,
      setup: (rawDb) {
        final cipherRows = rawDb.select('PRAGMA cipher_version;');
        if (cipherRows.isEmpty) {
          throw StateError(
            'SQLCipher encryption library is unavailable. Refusing to open '
            'an unencrypted vault.',
          );
        }
        rawDb.execute("PRAGMA key = \"x'$hexKey'\";");
        rawDb.execute('PRAGMA foreign_keys = ON;');
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.select('SELECT count(*) FROM sqlite_master;');
      },
    );

    return AppDatabase._(executor);
  }

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _standardIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _addColumnIfMissing(m, creditCards, creditCards.pdfPassword);
        await m.createTable(statements);
        await m.createTable(statementTransactions);
      }
      if (from < 3) {
        await _addColumnIfMissing(m, creditCards, creditCards.billPayVpa);
        await _addColumnIfMissing(
          m,
          creditCards,
          creditCards.preferredUpiPackage,
        );
        await m.createTable(smsSyncCheckpoints);
      }
      if (from < 4) {
        await _addColumnIfMissing(m, creditCards, creditCards.availableLimit);
        await _addColumnIfMissing(m, creditCards, creditCards.cashLimit);
        await _addColumnIfMissing(m, creditCards, creditCards.limitUpdatedAt);

        await _addColumnIfMissing(m, statements, statements.billingPeriodStart);
        await _addColumnIfMissing(m, statements, statements.billingPeriodEnd);
        await _addColumnIfMissing(m, statements, statements.previousDues);
        await _addColumnIfMissing(m, statements, statements.paymentsCredits);
        await _addColumnIfMissing(m, statements, statements.purchasesDebit);
        await _addColumnIfMissing(m, statements, statements.financeCharges);
        await _addColumnIfMissing(
          m,
          statements,
          statements.availableCreditLimit,
        );
        await _addColumnIfMissing(m, statements, statements.availableCashLimit);
        await _addColumnIfMissing(m, statements, statements.rewardPoints);

        await m.createTable(cardTransactions);

        // Backfill unified ledger from existing statement_transactions rows
        // so historical parsed PDFs remain intact and visible.
        await customStatement('''
              INSERT INTO card_transactions (
                card_id, statement_id, tx_date, merchant, amount, is_credit,
                category, source, is_flagged_fee, flag_reason, is_emi_installment
              )
              SELECT
                card_id, statement_id, tx_date, merchant, CAST(ROUND(amount*100) AS INTEGER), is_credit,
                category, 'pdf', is_flagged_fee, flag_reason, 0
              FROM statement_transactions;
            ''');
      }
      if (from < 5) {
        // Remove retired BYOK AI chat history table while preserving all
        // financial records, statements, transactions, and sync checkpoints.
        await customStatement('DROP TABLE IF EXISTS ai_messages;');
      }
      if (from < 6) {
        // Bank balance snapshot+delta metadata (use constant default in ALTER
        // TABLE to satisfy SQLite, then backfill from updated_at).
        final hadBalanceUpdatedAt = await _columnExists(
          bankAccounts.actualTableName,
          'balance_updated_at',
        );
        if (!hadBalanceUpdatedAt) {
          await customStatement(
            'ALTER TABLE bank_accounts ADD COLUMN balance_updated_at INTEGER NOT NULL DEFAULT 0;',
          );
          await customStatement(
            "UPDATE bank_accounts SET balance_updated_at = COALESCE(NULLIF(updated_at, 0), CAST(strftime('%s', 'now') AS INTEGER));",
          );
        }
        await _addColumnIfMissing(
          m,
          bankAccounts,
          bankAccounts.lastBalanceSource,
        );

        await m.createTable(bankTransactions);

        // Credit card cycle-lock & source-priority columns.
        await _addColumnIfMissing(
          m,
          creditCards,
          creditCards.activeStatementDate,
        );
        await _addColumnIfMissing(m, creditCards, creditCards.activeDueDate);
        await _addColumnIfMissing(m, creditCards, creditCards.billSource);
        await _addColumnIfMissing(
          m,
          creditCards,
          creditCards.lastPaidCycleDate,
        );

        // Backfill cycle state from latest imported PDF statement per card.
        await customStatement('''
              UPDATE credit_cards
              SET
                active_statement_date = (
                  SELECT s.statement_date FROM statements s
                  WHERE s.card_id = credit_cards.id
                  ORDER BY s.statement_date DESC, s.id DESC
                  LIMIT 1
                ),
                active_due_date = (
                  SELECT s.due_date FROM statements s
                  WHERE s.card_id = credit_cards.id
                  ORDER BY s.statement_date DESC, s.id DESC
                  LIMIT 1
                ),
                bill_source = 'pdf',
                last_paid_cycle_date = CASE
                  WHEN is_paid_this_cycle = 1 THEN (
                    SELECT s.statement_date FROM statements s
                    WHERE s.card_id = credit_cards.id
                    ORDER BY s.statement_date DESC, s.id DESC
                    LIMIT 1
                  )
                  ELSE last_paid_cycle_date
                END
              WHERE EXISTS (
                SELECT 1 FROM statements s WHERE s.card_id = credit_cards.id
              );
            ''');
      }
      if (from < 7) {
        await _addColumnIfMissing(
          m,
          creditCards,
          creditCards.manualBillAnchorAt,
        );
        await _addColumnIfMissing(
          m,
          paymentHistory,
          paymentHistory.sourceSmsKey,
        );
        await m.createTable(processedSmsKeys);
      }
      if (from < 8) {
        await _addColumnIfMissing(m, paymentHistory, paymentHistory.isReverted);
        // A v7 host-only UID cannot be attributed to an account or
        // UIDVALIDITY. Discard only that cache. The next sync is bounded
        // to 25 messages / 30 days and historical PDFs default to archive.
        if (from == 7) {
          await customStatement('DROP TABLE IF EXISTS processed_imap_uids');
          await reconcileLegacyUndo();
        }
        await m.createTable(processedImapUids);
      }
      if (from < 9) {
        await _addColumnIfMissing(m, paymentHistory, paymentHistory.cycleAt);
        await _addColumnIfMissing(m, paymentHistory, paymentHistory.bankTxId);
        await _addColumnIfMissing(m, loans, loans.paidMonth);
        await _addColumnIfMissing(m, statements, statements.fingerprint);
        await _addColumnIfMissing(m, statements, statements.archived);
        await _addColumnIfMissing(
          m,
          cardTransactions,
          cardTransactions.eventKey,
        );
        await m.createTable(cardBillingCycles);
        await m.createTable(syncReviewItems);
        await migrateActiveCycles();
      }
      if (from < 10) {
        await _addColumnIfMissing(m, bankAccounts, bankAccounts.balanceKnown);
        await _addColumnIfMissing(m, loans, loans.firstTrackedMonth);
        await _addColumnIfMissing(m, creditCards, creditCards.fundingBankId);
        await _addColumnIfMissing(
          m,
          paymentHistory,
          paymentHistory.referenceHash,
        );
        await _addColumnIfMissing(m, paymentHistory, paymentHistory.ownsDebit);
        await _addColumnIfMissing(
          m,
          statementTransactions,
          statementTransactions.ledgerId,
        );
        await m.createTable(standardRecords);
        await customStatement(
          'UPDATE loans SET first_tracked_month=CAST(strftime(\'%s\',\'now\') AS INTEGER)',
        );
        await _migratePaise();
        await _standardIndexes();
        await linkStatementRows();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _standardIndexes() async {
    for (final index in [
      'standard_records(kind,status,at)',
      'bank_transactions(account_id,tx_date,id)',
      'card_transactions(card_id,tx_date,id)',
      'card_transactions(tx_date)',
      'card_transactions(statement_id)',
      'statement_transactions(ledger_id)',
      'payment_history(entity_type,entity_id,cycle_at,is_reverted)',
    ]) {
      final name = index.replaceAll(RegExp('[^a-z_]'), '_');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_$name ON $index');
    }
  }

  Future<void> _migratePaise() async {
    for (final table in [
      'credit_cards',
      'bank_accounts',
      'bank_transactions',
      'loans',
      'payment_history',
      'statements',
      'statement_transactions',
      'card_transactions',
    ]) {
      final columns = await customSelect('PRAGMA table_info($table)').get();
      for (final column in columns) {
        if (column.read<String>('type').toUpperCase() != 'REAL') continue;
        final name = column.read<String>('name');
        if (!RegExp(r'^[a-z_]+$').hasMatch(name)) {
          throw const FormatException('Unexpected money column');
        }
        final required = column.read<int>('notnull') == 1
            ? 'NOT NULL DEFAULT 0'
            : '';
        await customStatement(
          'ALTER TABLE $table RENAME COLUMN $name TO legacy_$name',
        );
        await customStatement(
          'ALTER TABLE $table ADD COLUMN $name INTEGER $required',
        );
        await customStatement(
          'UPDATE $table SET $name=CAST(ROUND(ROUND(legacy_$name*100,6)) AS INTEGER)',
        );
        final errors = await customSelect(
          'SELECT COUNT(*) AS n FROM $table WHERE $name IS NOT ROUND(ROUND(legacy_$name*100,6))',
        ).getSingle();
        if (errors.read<int>('n') != 0) {
          throw const FormatException('Paise conversion mismatch');
        }
        await customStatement('ALTER TABLE $table DROP COLUMN legacy_$name');
      }
    }
  }

  Future<void> linkStatementRows() => customStatement('''
    UPDATE statement_transactions AS s SET ledger_id=(
      SELECT CASE WHEN COUNT(*)=1 THEN MIN(t.id) END FROM card_transactions t
      WHERE t.statement_id=s.statement_id AND t.card_id=s.card_id AND t.tx_date=s.tx_date
        AND t.amount=s.amount AND t.is_credit=s.is_credit AND lower(trim(t.merchant))=lower(trim(s.merchant)))
    WHERE ledger_id IS NULL AND 1=(SELECT COUNT(*) FROM statement_transactions x WHERE x.statement_id=s.statement_id
      AND x.amount=s.amount AND x.tx_date=s.tx_date AND x.is_credit=s.is_credit AND lower(trim(x.merchant))=lower(trim(s.merchant)))
  ''');

  /// Retain original history, including ambiguous legacy rows. Only bind
  /// current payments when they agree with the saved balance to the paise.
  Future<void> migrateActiveCycles({bool paise = false}) async {
    final factor = paise ? 1 : 100;
    await customStatement('''
      UPDATE loans SET paid_month = CAST(strftime('%Y%m','now','localtime') AS INTEGER)
      WHERE is_paid_this_month = 1 AND paid_month IS NULL
    ''');
    await customStatement('''
      INSERT OR IGNORE INTO card_billing_cycles
        (card_id, statement_date, due_date, billed_paise, minimum_paise, source, needs_review)
      SELECT id, active_statement_date, active_due_date, ROUND(total_due*$factor),
             ROUND(min_due*$factor), bill_source,
             ROUND((CASE WHEN is_paid_this_cycle THEN total_due ELSE paid_amount END)*$factor)
               != COALESCE((SELECT SUM(ROUND(amount*$factor)) FROM payment_history p
                   WHERE p.entity_type='card' AND p.entity_id=c.id AND p.is_reverted=0
                     AND p.paid_at >= c.active_statement_date),0)
      FROM credit_cards c WHERE active_statement_date IS NOT NULL AND active_due_date IS NOT NULL
    ''');
    await customStatement('''
      UPDATE payment_history SET cycle_at = (
        SELECT CASE WHEN needs_review THEN 0 ELSE statement_date END
        FROM card_billing_cycles b WHERE b.card_id=payment_history.entity_id
          AND payment_history.paid_at >= b.statement_date
        ORDER BY statement_date DESC LIMIT 1
      ) WHERE entity_type='card' AND cycle_at IS NULL
    ''');
    await customStatement('''
      INSERT INTO payment_history (entity_type,entity_id,amount,paid_at,note,cycle_at)
      SELECT 'card',c.id,CASE WHEN c.is_paid_this_cycle THEN c.total_due ELSE c.paid_amount END,
        b.statement_date,'Imported payment balance - review',b.statement_date
      FROM credit_cards c JOIN card_billing_cycles b ON b.card_id=c.id
        AND b.statement_date=c.active_statement_date
      WHERE b.needs_review AND (c.paid_amount>0 OR (c.is_paid_this_cycle AND c.total_due>0))
        AND NOT EXISTS (SELECT 1 FROM payment_history p WHERE p.entity_type='card'
          AND p.entity_id=c.id AND p.cycle_at=b.statement_date)
    ''');
  }

  /// Recover unambiguous Undo state from v7 vaults and their backups.
  /// An edit anchor alone does not invalidate partial payments.
  Future<void> reconcileLegacyUndo() => customStatement('''
    UPDATE payment_history SET is_reverted = 1
    WHERE entity_type = 'card' AND (
      source_sms_key IN (
        SELECT dedupe_key FROM processed_sms_keys WHERE status = 'reverted'
      ) OR EXISTS (
        SELECT 1 FROM credit_cards c WHERE c.id = payment_history.entity_id
          AND c.is_paid_this_cycle = 0 AND c.paid_amount = 0
          AND payment_history.paid_at BETWEEN c.active_statement_date
                                         AND c.manual_bill_anchor_at
      )
    )
  ''');

  Future<bool> _columnExists(String tableName, String columnName) async {
    final rows = await customSelect('PRAGMA table_info("$tableName");').get();
    return rows.any((row) => row.read<String>('name') == columnName);
  }

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final exists = await _columnExists(table.actualTableName, column.name);
    if (!exists) {
      await m.addColumn(table, column);
    }
  }
}
