import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/statements/parser/statement_parser.dart';

void main() {
  final savedCards = [
    const CardMatchCandidate(
      id: 1,
      bankName: 'HDFC',
      cardName: 'Infinia Reserve',
      last4: '4682',
    ),
    const CardMatchCandidate(
      id: 2,
      bankName: 'Axis',
      cardName: 'Burgundy Silk',
      last4: '7194',
    ),
    const CardMatchCandidate(
      id: 3,
      bankName: 'SBI',
      cardName: 'Cashback Elite',
      last4: '8823',
    ),
    const CardMatchCandidate(
      id: 4,
      bankName: 'ICICI',
      cardName: 'Coral Rewards',
      last4: '5510',
    ),
  ];

  group('StatementParser \u2014 Indian bank fixtures', () {
    test('parses HDFC statement headers, transactions, categories, fees & duplicates', () {
      const hdfcFixture = '''
HDFC BANK CREDIT CARD STATEMENT
Card No: 4375 XXXX XXXX 4682
Statement Date: 15/12/2026
Payment Due Date: 04/01/2027
Total Amount Due: Rs. 48,250.00
Minimum Amount Due: Rs. 2,410.00
Credit Limit: Rs. 8,00,000.00

Domestic Transactions
01/12/2026  SWIGGY BANGALORE                645.00
01/12/2026  SWIGGY BANGALORE                645.00
04/12/2026  AMAZON RETAIL INDIA           4,999.00
06/12/2026  NETFLIX.COM MUMBAI              649.00
08/12/2026  AIRTEL POSTPAID                 799.00
10/12/2026  APOLLO PHARMACY                 420.00
11/12/2026  INDIGO AIRLINES              24,500.00
12/12/2026  PAYMENT RECEIVED THANK YOU   15,000.00 Cr
14/12/2026  FOREX MARKUP FEE                520.00
14/12/2026  IGST ON FEE @18%                 93.60
15/12/2026  FINANCE CHARGES               1,250.00
''';

      final result = StatementParser.parse(
        extractedText: hdfcFixture,
        candidates: savedCards,
      );

      expect(result.header.detectedBank, 'HDFC');
      expect(result.header.last4, '4682');
      expect(result.header.statementDate, DateTime(2026, 12, 15));
      expect(result.header.dueDate, DateTime(2027, 1, 4));
      expect(result.header.billingMonth, '2026-12');
      expect(result.header.totalDue, 48250.0);
      expect(result.header.minDue, 2410.0);
      expect(result.header.creditLimit, 800000.0);
      expect(result.matchedCard?.cardId, 1);

      expect(result.transactions.length, 11);
      expect(result.totalCredits, 15000.0);
      expect(result.totalFees, closeTo(520.0 + 93.60 + 1250.0, 0.01));

      // Categories
      expect(result.transactions[0].category, StatementCategories.foodDining);
      expect(result.transactions[2].category, StatementCategories.shopping);
      expect(result.transactions[3].category, StatementCategories.subscriptions);
      expect(result.transactions[4].category, StatementCategories.billsUtilities);
      expect(result.transactions[5].category, StatementCategories.health);
      expect(result.transactions[6].category, StatementCategories.travelFuel);
      expect(result.transactions[7].isCredit, isTrue);
      expect(result.transactions[7].category, StatementCategories.paymentsCredits);
      expect(result.transactions[8].category, StatementCategories.feesInterest);

      // Duplicate Swiggy on 01/12/2026 flagged
      expect(
        result.alerts.any((a) => a.type == FeeAlertType.duplicateCharge),
        isTrue,
      );
      // Fees flagged (forex, IGST on fee, finance charges)
      expect(
        result.alerts.where((a) => a.type == FeeAlertType.feeOrCharge).length,
        3,
      );
      // Large transaction (IndiGo 24,500 > 35% of spend 34,471.60)
      expect(
        result.alerts.any(
          (a) =>
              a.type == FeeAlertType.largeTransaction &&
              a.amount == 24500.0,
        ),
        isTrue,
      );
    });

    test('parses Axis tabular header & Cr credits cleanly', () {
      const axisFixture = '''
AXIS BANK
Card Number: 5412 XXXX XXXX 7194
Statement Date: 12 Dec 2026
Payment Due Date    Total Amount Due    Minimum Amount Due
02 Jan 2027         26,800.50           1,340.00
Total Credit Limit: \u20B94,50,000.00

03 Dec 2026  ZOMATO ORDER                  1,120.00
05 Dec 2026  MYNTRA DESIGNS                3,450.50
07 Dec 2026  UBER INDIA TRIP                 380.00
09 Dec 2026  AMAZON REFUND                 1,200.00 CR
11 Dec 2026  LATE PAYMENT FEE                950.00
''';

      final result = StatementParser.parse(
        extractedText: axisFixture,
        candidates: savedCards,
      );

      expect(result.header.detectedBank, 'Axis');
      expect(result.header.last4, '7194');
      expect(result.header.statementDate, DateTime(2026, 12, 12));
      expect(result.header.dueDate, DateTime(2027, 1, 2));
      expect(result.header.totalDue, 26800.50);
      expect(result.header.minDue, 1340.0);
      expect(result.header.creditLimit, 450000.0);
      expect(result.matchedCard?.cardId, 2);

      expect(result.transactions.length, 5);
      expect(result.totalCredits, 1200.0);
      expect(result.totalFees, 950.0);
      expect(
        result.transactions.last.flagReason,
        contains('Late payment'),
      );
    });

    test('parses SBI Card statement with DD-MMM-YY dates and overlimit fee', () {
      const sbiFixture = '''
SBI Card Statement
Card ending in **** 8823
Statement Date: 18-Dec-26
Payment Due Date: 07-Jan-27
Total Due: INR 14,500.00
Minimum Due: INR 725.00

02-Dec-26  HPCL FUEL STATION              3,200.00
05-Dec-26  JIO FIBER BROADBAND            1,178.82
10-Dec-26  FLIPKART INTERNET              9,521.18
17-Dec-26  OVERLIMIT FEE                    600.00
''';

      final result = StatementParser.parse(
        extractedText: sbiFixture,
        candidates: savedCards,
      );

      expect(result.header.detectedBank, 'SBI');
      expect(result.header.last4, '8823');
      expect(result.header.statementDate, DateTime(2026, 12, 18));
      expect(result.header.dueDate, DateTime(2027, 1, 7));
      expect(result.header.totalDue, 14500.0);
      expect(result.header.minDue, 725.0);
      expect(result.matchedCard?.cardId, 3);

      expect(result.transactions.length, 4);
      expect(result.totalFees, 600.0);
      expect(
        result.transactions[0].category,
        StatementCategories.travelFuel,
      );
      expect(
        result.transactions[1].category,
        StatementCategories.billsUtilities,
      );
      expect(
        result.transactions[3].flagReason,
        contains('Overlimit'),
      );
    });

    test('parses ICICI Bank statement with negative credits & merchant matching', () {
      const iciciFixture = '''
ICICI Bank Credit Card
Card Number: XX5510
Statement Date: 10/12/2026
Due Date: 28/12/2026
Total Amount Due: \u20B911,840.00
Minimum Amount Due: \u20B9592.00

01/12/2026  BLINKIT GROCERIES               840.00
03/12/2026  SPOTIFY INDIA                   119.00
05/12/2026  LOCAL BOOKSHOP                1,200.00
07/12/2026  CASHBACK CREDIT                 -250.00
09/12/2026  ANNUAL FEE                      500.00
''';

      final result = StatementParser.parse(
        extractedText: iciciFixture,
        candidates: savedCards,
      );

      expect(result.header.detectedBank, 'ICICI');
      expect(result.header.last4, '5510');
      expect(result.header.totalDue, 11840.0);
      expect(result.header.minDue, 592.0);
      expect(result.matchedCard?.cardId, 4);

      expect(result.transactions.length, 5);
      expect(result.transactions[0].category, StatementCategories.foodDining);
      expect(result.transactions[1].category, StatementCategories.subscriptions);
      expect(result.transactions[2].category, StatementCategories.other);
      expect(result.transactions[3].isCredit, isTrue);
      expect(result.totalCredits, 250.0);
      expect(result.totalFees, 500.0);
    });
  });
}
