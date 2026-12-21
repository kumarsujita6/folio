import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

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

      // 2. Open with Drift v2 executor over the same in-memory v1 database.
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
      final updatedCard = await (db.select(db.creditCards)
            ..where((t) => t.id.equals(card.id)))
          .getSingle();
      expect(updatedCard.pdfPassword, 'AMIT1408');

      // 5. New statements & statement_transactions tables work with FK cascade.
      final stmtId = await db.into(db.statements).insert(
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
      await db.into(db.statementTransactions).insert(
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
}
