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
    Loans,
    PaymentHistory,
    Statements,
    StatementTransactions,
    CardTransactions,
    SmsSyncCheckpoints,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase.forTesting(super.executor);

  AppDatabase._(super.executor);

  /// Opens (or initializes) the AES-256 encrypted local vault file.
  static Future<AppDatabase> openEncrypted({DbKeyManager? keyManager}) async {
    final manager = keyManager ?? DbKeyManager();
    final hexKey = await manager.getOrCreateHexKey();
    final dir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dir.path, 'folio_vault.db'));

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
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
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
            await _addColumnIfMissing(
              m,
              creditCards,
              creditCards.availableLimit,
            );
            await _addColumnIfMissing(m, creditCards, creditCards.cashLimit);
            await _addColumnIfMissing(
              m,
              creditCards,
              creditCards.limitUpdatedAt,
            );

            await _addColumnIfMissing(
              m,
              statements,
              statements.billingPeriodStart,
            );
            await _addColumnIfMissing(
              m,
              statements,
              statements.billingPeriodEnd,
            );
            await _addColumnIfMissing(m, statements, statements.previousDues);
            await _addColumnIfMissing(
              m,
              statements,
              statements.paymentsCredits,
            );
            await _addColumnIfMissing(m, statements, statements.purchasesDebit);
            await _addColumnIfMissing(m, statements, statements.financeCharges);
            await _addColumnIfMissing(
              m,
              statements,
              statements.availableCreditLimit,
            );
            await _addColumnIfMissing(
              m,
              statements,
              statements.availableCashLimit,
            );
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
                card_id, statement_id, tx_date, merchant, amount, is_credit,
                category, 'pdf', is_flagged_fee, flag_reason, 0
              FROM statement_transactions;
            ''');
          }
          if (from < 5) {
            // Remove retired BYOK AI chat history table while preserving all
            // financial records, statements, transactions, and sync checkpoints.
            await customStatement('DROP TABLE IF EXISTS ai_messages;');
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final rows = await customSelect(
      'PRAGMA table_info("${table.actualTableName}");',
    ).get();
    final exists = rows.any((row) => row.read<String>('name') == column.name);
    if (!exists) {
      await m.addColumn(table, column);
    }
  }
}
