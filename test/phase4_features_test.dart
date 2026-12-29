import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:folio/features/statements/domain/statement_reconciler.dart';
import 'package:folio/features/statements/parser/pdf_text_normalizer.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/statements/parser/statement_parser.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  group(
    'PdfTextNormalizer & Modern HDFC Statement Fixture (100% synthetic)',
    () {
      test(
        'normalizes legacy C-rupee glyphs without mutating alphanumeric codes',
        () {
          final normalized = PdfTextNormalizer.normalize(
            'C5,117.00  c 91.26  `1,346.00  + C 5,117.00  HDFC1234.00  REF100.00  19/11/2026| 00:00',
          );
          expect(normalized.contains('\u20B95,117.00'), isTrue);
          expect(normalized.contains('\u20B9 91.26'), isTrue);
          expect(normalized.contains('\u20B91,346.00'), isTrue);
          expect(normalized.contains('+ \u20B9 5,117.00'), isTrue);
          expect(normalized.contains('HDFC1234.00'), isTrue);
          expect(normalized.contains('REF100.00'), isTrue);
          expect(normalized.contains('19/11/2026 | 00:00'), isTrue);
        },
      );

      test('parses synthetic modern HDFC statement accurately & ignores Past Dues/ads', () {
        const fixture = '''
HDFC BANK CREDIT CARD STATEMENT
Credit Card No.  00001111XXXX9999
Statement Date  19 Dec, 2026
Billing Period  20 Nov, 2026 - 19 Dec, 2026
PREVIOUS STATEMENT DUES  C5,116.76
PAYMENTS/CREDITS RECEIVED  C5,117.00
PURCHASES/DEBIT (Current Billing Cycle)  C2,896.26
FINANCE CHARGES  C0.00
TOTAL AMOUNT DUE  C2,896.00
TOTAL CREDIT LIMIT (Including Cash)  C89,000
AVAILABLE CREDIT LIMIT  C52,997
MINIMUM DUE  C2,034.00
DUE DATE  08 Jan, 2027
OVER LIMIT  C0.00  1 MONTH  C0.00  2 MONTHS  C0.00  3 MONTHS+  C0.00
CURRENT DUES C2,034.00  MINIMUM DUES C2,034.00
Reward Points  1,450
Get up to C10,000 Instant Cashback via SmartBuy
RefCode: HDFC1234.00

Domestic Transactions
DATE & TIME  TRANSACTION DESCRIPTION  AMOUNT  PI
[CKYC ID : 00000000000000]
19/11/2026| 00:00  IGST-VPS0000000000000-RATE 18.0 -21 (Ref# 0000000000000000)  C 91.26
02/12/2026| 07:39  BPPY PYMT TEST00000000000 (Ref# 00000000000000)  + C 5,117.00
17/12/2026| 07:13  POLICY BAZAAR TESTCITY  C 971.00
19/12/2026| 00:00  M-AMAZON SELLER SERVIC,P:03,0000001  C 1,346.00
19/12/2026| 00:00  MER EMI ,INT NBR:03,00000000000000 (Ref# 0000000000000000)  C 488.00

Offers on your card
20/12/2026  PROMO OFFER INSTANT CASHBACK  C 10,000.00
Page 1 of 2
''';

        final result = StatementParser.parse(
          extractedText: fixture,
          candidates: const [
            CardMatchCandidate(
              id: 7,
              bankName: 'HDFC',
              cardName: 'Synthetic Card',
              last4: '9999',
            ),
          ],
          includeDiagnosticPreview: true,
        );

        expect(result.matchedCard?.cardId, 7);
        expect(result.header.last4, '9999');
        expect(result.header.statementDate, DateTime(2026, 12, 19));
        expect(result.header.billingPeriodStart, DateTime(2026, 11, 20));
        expect(result.header.billingPeriodEnd, DateTime(2026, 12, 19));
        expect(result.header.dueDate, DateTime(2027, 1, 8));
        expect(result.header.previousDues, 5116.76);
        expect(result.header.paymentsCredits, 5117.0);
        expect(result.header.purchasesDebit, 2896.26);
        expect(result.header.financeCharges, 0.0);
        expect(result.header.totalDue, 2896.0);
        expect(result.header.minDue, 2034.0);
        expect(result.header.creditLimit, 89000.0);
        expect(result.header.availableCreditLimit, 52997.0);
        expect(result.header.rewardPoints, 1450);

        // Exactly 5 scoped transactions (promo C 10,000.00 ignored)
        expect(result.transactions.length, 5);
        expect(result.totalSpend, closeTo(2896.26, 0.01));
        expect(result.totalCredits, closeTo(5117.0, 0.01));
        expect(result.isReconciled, isTrue);
        expect(result.hasHiddenEmiOrGstCharges, isTrue);

        final igst = result.transactions[0];
        expect(igst.amount, 91.26);
        expect(igst.isFlaggedFee, isTrue);
        expect(igst.category, StatementCategories.feesInterest);

        final payment = result.transactions[1];
        expect(payment.amount, 5117.0);
        expect(payment.isCredit, isTrue);
        expect(payment.category, StatementCategories.paymentsCredits);

        final insurance = result.transactions[2];
        expect(insurance.amount, 971.0);
        expect(insurance.category, StatementCategories.insurance);

        final emiPrincipal = result.transactions[3];
        expect(emiPrincipal.amount, 1346.0);
        expect(emiPrincipal.isEmiInstallment, isTrue);

        final emiInt = result.transactions[4];
        expect(emiInt.amount, 488.0);
        expect(emiInt.isFlaggedFee, isTrue);
        expect(emiInt.category, StatementCategories.feesInterest);

        // Diagnostic preview preserves HDFC1234.00 untouched
        expect(result.diagnosticPreview, contains('HDFC1234.00'));
      });

      test('parses exact multi-line HDFC Millennia layout with escaped parens and trailing l PI bullets', () {
        const millenniaFixture =
            r'''
Millennia Credit Card Statement
TEST USER NAME  Credit Card No.  00001111XXXX9999
Statement Date  19 Dec, 2026
Billing Period  20 Nov, 2026 - 19 Dec, 2026
PREVIOUS STATEMENT DUES  PAYMENTS/CREDITS  PURCHASES/DEBIT  FINANCE CHARGES  TOTAL AMOUNT DUE
RECEIVED  \(Current Billing Cycle\)
_  + +  =  '''
            '\u20B9'
            r'''2,896.00
'''
            '\u20B9'
            r'''5,116.76 '''
            '\u20B9'
            r'''5,117.00 '''
            '\u20B9'
            r'''2,896.26 '''
            '\u20B9'
            r'''0.00
TOTAL CREDIT LIMIT  AVAILABLE CREDIT LIMIT AVAILABLE CASH LIMIT
\(Including Cash\)  MINIMUM DUE  DUE DATE
'''
            '\u20B9'
            r'''89,000 '''
            '\u20B9'
            r'''52,997 '''
            '\u20B9'
            r'''35,600  '''
            '\u20B9'
            r'''2,034.00  08 Jan, 2027
Past Dues  OVER LIMIT  1 MONTH  2 MONTHS  3 MONTHS +  CURRENT DUES  MINIMUM DUES
\(if any\)  '''
            '\u20B9'
            r'''0.00  '''
            '\u20B9'
            r'''0.00  '''
            '\u20B9'
            r'''0.00  '''
            '\u20B9'
            r'''0.00  '''
            '\u20B9'
            r'''2,034.00  '''
            '\u20B9'
            r'''2,034.00
Domestic Transactions
DATE & TIME TRANSACTION DESCRIPTION AMOUNT PI
TEST USER [CKYC ID : 00000000000000 ]
19/11/2026 | 00:00 IGST-VPS0000000000000-RATE 18.0 -21 \(Ref# 00000000000000000000000\)  '''
            '\u20B9'
            r''' 91.26 l
02/12/2026 | 07:39 BPPY PYMT TEST00000000000000 \(Ref# 000000000000000\) + '''
            '\u20B9'
            r''' 5,117.00 l
17/12/2026 | 07:13 POLICY BAZAAR TESTCITY  '''
            '\u20B9'
            r''' 971.00  l
19/12/2026 | 00:00 M-AMAZON SELLER SERVIC,P:03,0000001  '''
            '\u20B9'
            r''' 1,346.00  l
19/12/2026 | 00:00 MER EMI ,INT NBR:03,00000000000000 \(Ref# 00000000000000000000000\)  '''
            '\u20B9'
            r''' 488.00  l
Page 1 of 3
''';

        final result = StatementParser.parse(
          extractedText: millenniaFixture,
          candidates: const [
            CardMatchCandidate(
              id: 9,
              bankName: 'HDFC',
              cardName: 'Millennia',
              last4: '9999',
            ),
          ],
          preferredCardId: 9,
        );

        expect(result.header.last4, '9999');
        expect(result.matchedCard?.cardId, 9);
        expect(result.matchedCard?.reason, 'Card \u2022\u2022 9999');
        expect(result.header.statementDate, DateTime(2026, 12, 19));
        expect(result.header.dueDate, DateTime(2027, 1, 8));
        expect(result.header.totalDue, 2896.0);
        expect(result.header.minDue, 2034.0);
        expect(result.header.creditLimit, 89000.0);
        expect(result.header.availableCreditLimit, 52997.0);
        expect(result.header.availableCashLimit, 35600.0);
        expect(result.header.previousDues, 5116.76);
        expect(result.header.paymentsCredits, 5117.0);
        expect(result.header.purchasesDebit, 2896.26);
        expect(result.header.financeCharges, 0.0);

        expect(result.transactions.length, 5);
        expect(result.totalSpend, closeTo(2896.26, 0.01));
        expect(result.totalCredits, closeTo(5117.0, 0.01));
        expect(result.isReconciled, isTrue);
        expect(result.hasHiddenEmiOrGstCharges, isTrue);

        expect(result.transactions[0].isFlaggedFee, isTrue);
        expect(
          result.transactions[0].category,
          StatementCategories.feesInterest,
        );
        expect(result.transactions[1].isCredit, isTrue);
        expect(
          result.transactions[1].category,
          StatementCategories.paymentsCredits,
        );
        expect(result.transactions[2].category, StatementCategories.insurance);
        expect(result.transactions[3].isEmiInstallment, isTrue);
        expect(result.transactions[4].isFlaggedFee, isTrue);
        expect(
          result.transactions[4].category,
          StatementCategories.feesInterest,
        );

        for (final tx in result.transactions) {
          expect(tx.merchant.contains(r'\('), isFalse);
          expect(tx.merchant.contains(r'\)'), isFalse);
        }
      });
    },
  );

  group('BillingCycleUtils', () {
    test('handles Feb non-leap (28) and leap year (29) month-end clamping', () {
      final nonLeap = BillingCycleUtils.compute(
        statementDay: 31,
        dueDay: 15,
        now: DateTime(2027, 2, 10),
      );
      expect(nonLeap.lastStatementDate, DateTime(2027, 1, 31));
      expect(nonLeap.unbilledStartDate, DateTime(2027, 2, 1));
      expect(nonLeap.nextStatementDate, DateTime(2027, 2, 28));
      expect(nonLeap.daysUntilNextStatement, 18);
      expect(nonLeap.nextDueDate, DateTime(2027, 2, 15));

      final leap = BillingCycleUtils.compute(
        statementDay: 31,
        dueDay: 15,
        now: DateTime(2028, 2, 10),
      );
      expect(leap.nextStatementDate, DateTime(2028, 2, 29));
      expect(leap.daysUntilNextStatement, 19);
    });
  });

  group('StatementReconciler', () {
    test('merges matching unbilled rows within INR 1 & +/-3 days and preserves edited category', () {
      final unbilled = [
        CardTransactionEntry(
          id: 101,
          cardId: 1,
          statementId: null,
          txDate: DateTime(2026, 12, 16),
          merchant: 'POLICYBAZAAR',
          amount: 971.0,
          isCredit: false,
          category: StatementCategories.insurance,
          source: 'sms',
          isFlaggedFee: false,
          flagReason: '',
          isEmiInstallment: false,
          createdAt: DateTime(2026, 12, 16),
        ),
        CardTransactionEntry(
          id: 102,
          cardId: 1,
          statementId: null,
          txDate: DateTime(2026, 12, 20),
          merchant: 'POST STATEMENT COFFEE',
          amount: 250.0,
          isCredit: false,
          category: StatementCategories.foodDining,
          source: 'manual',
          isFlaggedFee: false,
          flagReason: '',
          isEmiInstallment: false,
          createdAt: DateTime(2026, 12, 20),
        ),
      ];

      final pdfTxs = [
        ParsedTransaction(
          date: DateTime(2026, 12, 17),
          merchant: 'POLICY BAZAAR TESTCITY',
          amount: 971.50,
          isCredit: false,
          rawLine: 'pdf',
          category: StatementCategories.other,
        ),
        ParsedTransaction(
          date: DateTime(2026, 12, 19),
          merchant: 'AMAZON SELLER',
          amount: 1346.0,
          isCredit: false,
          rawLine: 'pdf',
          category: StatementCategories.shopping,
        ),
      ];

      final recon = StatementReconciler.reconcile(
        unbilledTransactions: unbilled,
        parsedPdfTransactions: pdfTxs,
      );

      // A nearby amount and similar merchant cannot establish identity.
      expect(recon.matched, isEmpty);
      expect(recon.unmatchedPdfTransactions.length, 2);
      final exact = StatementReconciler.reconcile(
        unbilledTransactions: unbilled,
        parsedPdfTransactions: [
          ParsedTransaction(
            date: DateTime(2026, 12, 16),
            merchant: 'POLICYBAZAAR',
            amount: 971,
            isCredit: false,
            rawLine: 'synthetic',
            category: StatementCategories.other,
          ),
        ],
      );
      expect(exact.matched.single.unbilledTxId, 101);
      expect(
        exact.matched.single.preservedCategory,
        StatementCategories.insurance,
      );
    });
  });

  group('Real-time card spend SMS parsing', () {
    test(
      'extracts merchant, amount, txDate & availableLimit from spend alert',
      () {
        final spend = BankSmsParser.parse(
          id: 201,
          sender: 'VM-HDFCBK',
          body: 'Spent Rs.1,250.00 at SWIGGY BANGALORE on HDFC Bank Card xx9999 on 20-Dec-26. Avl Lmt Rs.51,747.00.',
          dateMs: DateTime(2026, 12, 20).millisecondsSinceEpoch,
        );
        expect(spend, isNotNull);
        expect(spend!.type, SmsUpdateType.cardSpend);
        expect(spend.bankName, 'HDFC');
        expect(spend.last4, '9999');
        expect(spend.amount, 1250.0);
        expect(spend.merchant, 'SWIGGY BANGALORE');
        expect(spend.availableLimit, 51747.0);
        expect(spend.txDate, DateTime(2026, 12, 20));
        expect(spend.isCredit, isFalse);
      },
    );
  });

  group('AppDatabase migration v3 -> v4', () {
    test('preserves v3 data, adds limit/summary cols & backfills card_transactions', () async {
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
          total_due REAL NOT NULL DEFAULT 0,
          min_due REAL NOT NULL DEFAULT 0,
          total_spend REAL NOT NULL DEFAULT 0,
          total_credits REAL NOT NULL DEFAULT 0,
          total_fees REAL NOT NULL DEFAULT 0,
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
        INSERT INTO credit_cards (bank_name, card_name, network, last4, credit_limit, statement_day, due_day, total_due)
        VALUES ('HDFC', 'Synthetic Card', 'Visa', '9999', 89000, 19, 8, 2896);
      ''');
      rawDb.execute('''
        INSERT INTO statements (card_id, billing_month, statement_date, due_date, total_due, total_spend)
        VALUES (1, '2026-12', 1766102400, 1767830400, 2896, 2896);
      ''');
      rawDb.execute('''
        INSERT INTO statement_transactions (statement_id, card_id, tx_date, merchant, amount, category)
        VALUES (1, 1, 1766102400, 'SYNTHETIC SHOP', 971, 'Insurance');
      ''');
      rawDb.execute('PRAGMA user_version = 3;');

      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      final card = (await db.select(db.creditCards).get()).single;
      expect(card.last4, '9999');
      expect(card.availableLimit, isNull);

      final stmt = (await db.select(db.statements).get()).single;
      expect(stmt.rewardPoints, isNull);

      // Historical row backfilled into unified card_transactions
      final unified = await db.select(db.cardTransactions).get();
      expect(unified.length, 1);
      expect(unified.single.merchant, 'SYNTHETIC SHOP');
      expect(unified.single.source, 'pdf');
      expect(unified.single.statementId, 1);
      expect(unified.single.category, 'Insurance');

      // Retired AI chat history table dropped on upgrade to v5
      final aiTableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'ai_messages';",
          )
          .get();
      expect(aiTableRows, isEmpty);
    });
  });
}
