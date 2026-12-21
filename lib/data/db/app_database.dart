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
    AiMessages,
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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(creditCards, creditCards.pdfPassword);
            await m.createTable(statements);
            await m.createTable(statementTransactions);
          }
          if (from < 3) {
            await m.addColumn(creditCards, creditCards.billPayVpa);
            await m.addColumn(creditCards, creditCards.preferredUpiPackage);
            await m.createTable(aiMessages);
            await m.createTable(smsSyncCheckpoints);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
