import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/statements/parser/statement_parser.dart';

const _headers =
    'Total Payment Due Minimum Payment Due Statement Period '
    'Payment Due Date Statement Generation Date';
const _values =
    '4,215.50 Dr 1,620.00 Dr 24/11/2026 - 22/12/2026 11/01/2027 22/12/2026';
const _equation = '''
Account Summary
Previous Balance - Payments + Purchases + Cash + Fees + Interest = Total Payment Due
500.00 - 500.00 + 4,000.00 + 0.00 + 15.50 + 200.00 = 4,215.50 Dr
''';
const _example = '''
Finance Charge calculation
Total Payment Due: 9,412.65
Minimum Payment Due: 2,140.65
Statement Date: 03/03/2026
Payment Due Date: 20/03/2026
Credit Limit: 99999
Available Credit Limit: 88888
''';

ParsedStatementHeader _parse(String text) =>
    StatementParser.parse(extractedText: text).header;

void _check(ParsedStatementHeader h) {
  expect(h.totalDue, 4215.50);
  expect(h.minDue, 1620);
  expect(h.billingPeriodStart, DateTime(2026, 11, 24));
  expect(h.billingPeriodEnd, DateTime(2026, 12, 22));
  expect(h.statementDate, DateTime(2026, 12, 22));
  expect(h.dueDate, DateTime(2027, 1, 11));
}

void main() {
  test('Axis horizontal summary ignores page two and stays current', () async {
    final h = _parse('''
Axis Bank 653047******1234
PAYMENT SUMMARY
$_headers
$_values
$_equation
**** End of Statement ****
Page 2
$_example
''');
    _check(h);
    expect(h.creditLimit, isNull);
    expect(h.availableCreditLimit, isNull);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'Axis',
            cardName: 'Synthetic',
            last4: '1234',
            statementDay: 22,
            dueDay: 11,
            activeStatementDate: Value(DateTime(2026, 12, 22)),
            activeDueDate: Value(DateTime(2027, 1, 11)),
            manualBillAnchorAt: Value(DateTime(2027, 1, 12)),
          ),
        );
    final card = await db.select(db.creditCards).getSingle();
    bool historical(DateTime statement, DateTime due, DateTime now) =>
        BillingCycleUtils.isHistoricalStatement(
          parsedStatementDate: statement,
          parsedDueDate: due,
          card: card,
          now: now,
        );
    expect(
      historical(h.statementDate!, h.dueDate!, DateTime(2026, 12, 30)),
      isFalse,
    );
    expect(
      historical(h.statementDate!, h.dueDate!, DateTime(2027, 1, 14)),
      isFalse,
    );
    expect(
      historical(DateTime(2026, 12, 16), h.dueDate!, DateTime(2026, 12, 30)),
      isFalse,
    );
    expect(
      historical(
        DateTime(2026, 11, 22),
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 30),
      ),
      isTrue,
    );
  });

  test('wrapped labels and values retain column order', () {
    _check(
      _parse(
        'PAYMENT SUMMARY\n${_headers.replaceAll(" ", "\n")}\n${_values.replaceAll(" ", "\n")}',
      ),
    );
  });

  test('reordered vertical cells bind to their own labels', () {
    _check(
      _parse('''
PAYMENT SUMMARY
Minimum Payment Due
1,620.00 Dr
Statement Generation Date
22/12/2026
Statement Period
24/11/2026 \u2013 22/12/2026
Total Payment Due
4,215.50 Dr
Payment Due Date
11/01/2027
'''),
    );
  });

  test('missing generation uses period end and never a transaction', () {
    _check(
      _parse(
        '$_headers\n4,215.50 Dr 1,620.00 Dr 24/11/2026 to 22/12/2026 11/01/2027\n18/12/2026 MOCK SHOP 55.00 Dr',
      ),
    );
  });

  test('generation differs from closing date in reordered header row', () {
    final h = _parse('''
PAYMENT SUMMARY
Statement Period | Minimum Payment Due | Total Payment Due | Statement Generation Date | Payment Due Date
24/11/2026 - 22/12/2026 | 1,620.00 Dr | 4,215.50 Dr | 23/12/2026 | 11/01/2027
''');
    expect(h.statementDate, DateTime(2026, 12, 23));
    expect(h.dueDate, DateTime(2027, 1, 11));
    expect(h.totalDue, 4215.50);
    expect(h.minDue, 1620);
  });

  test('credit balances have zero payable', () {
    expect(_parse('Total Payment Due: 250.00 Cr').totalDue, 0);
    expect(
      _parse('$_headers\n${_values.replaceFirst("4,215.50 Dr", "250.00 Cr")}')
          .totalDue,
      0,
    );
  });

  test(
    'account equation overrides inline guesses and rejects excess minimum',
    () {
      final h = _parse(
        'Total Payment Due: 100.00\nMinimum Payment Due: 5000.00\n$_equation',
      );
      expect(h.totalDue, 4215.50);
      expect(h.minDue, isNull);
    },
  );

  test('period start cannot become due date', () {
    expect(
      _parse(
        'Statement Period: 24/11/2026 - 22/12/2026\nPayment Due Date: 24/11/2026',
      ).dueDate,
      isNull,
    );
  });

  for (final marker in [
    'End of Statement',
    'Finance Charge calculation',
    'Schedule of charges',
    'IMPORTANT MESSAGE',
    'Illustrative Example',
    'Sample Calculation',
    'Terms and Conditions',
  ]) {
    test('summary stops at $marker', () {
      final h = _parse(
        'Axis Bank\n$marker\n${_example.split("\n").skip(1).join("\n")}',
      );
      expect([
        h.totalDue,
        h.minDue,
        h.statementDate,
        h.dueDate,
        h.creditLimit,
        h.availableCreditLimit,
      ], everyElement(isNull));
    });
  }

  test('GST and fuel debits join EMI alerts, excluding reversals', () {
    final result = StatementParser.parse(
      extractedText: '''
Domestic Transactions
02/12/2026 EMI INTEREST 100.00 Dr
03/12/2026 GST 18.00 Dr
04/12/2026 FUEL SURCHARGE 10.00 Dr
05/12/2026 GST ON FUEL SURCHARGE 1.80 Dr
06/12/2026 FUEL SURCHARGE 10.00 Cr
''',
    );
    expect(
      result.alerts.where((a) => a.type == FeeAlertType.feeOrCharge),
      hasLength(4),
    );
    expect(result.totalFees, closeTo(129.80, 0.001));
  });
}
