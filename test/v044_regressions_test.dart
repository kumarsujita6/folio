import 'dart:async';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/core/utils/due_date_utils.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';
import 'package:folio/features/statements/parser/statement_models.dart';
import 'package:folio/features/statements/parser/statement_parser.dart';
import 'package:folio/features/statements/widgets/statement_review_sheet.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSettingsService extends SettingsService {
  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.dark;
  @override
  Future<bool> readBiometricEnabled() async => false;
  @override
  Future<bool> readRemindersEnabled() async => false;
}

void main() {
  group('BillingCycleUtils active cycle anchoring', () {
    test('today=2026-12-21, statementDay=20, dueDay=7 rolls due to Jan 7, 2027', () {
      final info = BillingCycleUtils.compute(
        statementDay: 20,
        dueDay: 7,
        now: DateTime(2026, 12, 21),
      );
      expect(info.lastStatementDate, DateTime(2026, 12, 20));
      expect(info.nextStatementDate, DateTime(2027, 1, 20));
      expect(info.daysUntilNextStatement, 30);
      expect(info.activeCycleDueDate, DateTime(2027, 1, 7));
      expect(BillingCycleUtils.lastStatementDate(20, DateTime(2026, 12, 21)), DateTime(2026, 12, 20));
      expect(BillingCycleUtils.nextStatementDate(20, DateTime(2026, 12, 21)), DateTime(2027, 1, 20));
    });

    test('today=2026-12-21, statementDay=5, dueDay=25 keeps due in Dec 2026', () {
      final info = BillingCycleUtils.compute(
        statementDay: 5,
        dueDay: 25,
        now: DateTime(2026, 12, 21),
      );
      expect(info.lastStatementDate, DateTime(2026, 12, 5));
      expect(info.activeCycleDueDate, DateTime(2026, 12, 25));
    });

    test('clamps day 30/31 safely across Feb 2026 and leap-year Feb 2028', () {
      final feb2026 = BillingCycleUtils.compute(
        statementDay: 31,
        dueDay: 30,
        now: DateTime(2026, 2, 10),
      );
      expect(feb2026.nextStatementDate, DateTime(2026, 2, 28));
      expect(
        BillingCycleUtils.dueDateForStatement(
          statementDate: DateTime(2026, 1, 31),
          statementDay: 31,
          dueDay: 30,
        ),
        DateTime(2026, 2, 28),
      );

      final feb2028 = BillingCycleUtils.compute(
        statementDay: 31,
        dueDay: 30,
        now: DateTime(2028, 2, 10),
      );
      expect(feb2028.nextStatementDate, DateTime(2028, 2, 29));
      expect(
        BillingCycleUtils.dueDateForStatement(
          statementDate: DateTime(2028, 1, 31),
          statementDay: 31,
          dueDay: 30,
        ),
        DateTime(2028, 2, 29),
      );
    });
  });

  group('ICICI parser hardening & filename fallback (synthetic only)', () {
    test('parses December 20, 2026 and January 7, 2027 while ignoring stale/promo dates', () {
      const fixture = '''
ICICI Bank Credit Card Statement
Card Number: 4111XXXXXXXX1234
Statement Date: December 20, 2026
Payment Due Date: January 7, 2027
Total Amount Due: Rs. 15,420.00
Minimum Amount Due: Rs. 771.00
Previous policy update effective 08 Nov 2023.
Special holiday offer valid till 26 Dec 2026.

05/12/2026  TEST MERCHANT CITY   15,420.00
''';
      final result = StatementParser.parse(
        extractedText: fixture,
        candidates: const [
          CardMatchCandidate(
            id: 1,
            bankName: 'ICICI',
            cardName: 'Synthetic Coral',
            last4: '1234',
          ),
        ],
      );
      expect(result.header.statementDate, DateTime(2026, 12, 20));
      expect(result.header.dueDate, DateTime(2027, 1, 7));
      expect(result.header.last4, '1234');
      expect(result.matchedCard?.cardId, 1);
    });

    test('returns null dueDate when omitted or stale (never grabs 08 Nov 2023 or 26 Dec 2026)', () {
      const missingDue = '''
ICICI Bank Credit Card Statement
Card Number: 4111XXXXXXXX1234
Statement Date: December 20, 2026
Total Amount Due: Rs. 15,420.00
Minimum Amount Due: Rs. 771.00
Previous revision on 08 Nov 2023.
Holiday promo expires 26 Dec 2026.
''';
      expect(
        StatementParser.parse(extractedText: missingDue).header.dueDate,
        isNull,
      );

      const staleDue = '''
ICICI Bank Credit Card Statement
Statement Date: December 20, 2026
Payment Due Date: 08 Nov 2023
Total Amount Due: Rs. 15,420.00
''';
      expect(
        StatementParser.parse(extractedText: staleDue).header.dueDate,
        isNull,
      );
    });

    test('falls back to masked digits in PDF filename when body lacks card number', () {
      const bodyWithoutCardNo = '''
ICICI Bank Statement
Statement Date: December 20, 2026
Payment Due Date: January 7, 2027
Total Amount Due: Rs. 2,500.00
''';
      final parsed = StatementParser.parse(
        extractedText: bodyWithoutCardNo,
        fileName: '4111XXXXXXXX1234_000000_Retail_NORM.pdf',
        candidates: const [
          CardMatchCandidate(
            id: 42,
            bankName: 'ICICI',
            cardName: 'Synthetic Amazon',
            last4: '1234',
          ),
        ],
      );
      expect(parsed.header.last4, '1234');
      expect(parsed.matchedCard?.cardId, 42);
    });
  });

  group('StatementReviewSheet reactive loading & estimated due date', () {
    testWidgets(
      'shows loading state during AsyncLoading, never false empty banner, then auto-selects & estimates due date',
      (tester) async {
        final controller = StreamController<List<CreditCardEntry>>();
        addTearDown(controller.close);

        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final cardId = await db.into(db.creditCards).insert(
              CreditCardsCompanion.insert(
                bankName: 'ICICI',
                cardName: 'Synthetic Coral',
                last4: '1234',
                statementDay: 20,
                dueDay: 7,
                totalDue: const Value(0),
              ),
            );
        final savedCard = (await db.select(db.creditCards).get()).single;

        final parsed = StatementParser.parse(
          extractedText: '''
ICICI Bank Credit Card Statement
Card Number: 4111XXXXXXXX1234
Statement Date: December 20, 2026
Total Amount Due: Rs. 9,850.00
Minimum Amount Due: Rs. 500.00
05/12/2026  TEST MERCHANT   9,850.00
''',
        );
        expect(parsed.header.dueDate, isNull);

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            settingsServiceProvider.overrideWithValue(_FakeSettingsService()),
            notificationServiceProvider.overrideWithValue(NotificationService()),
            creditCardsProvider.overrideWith((ref) => controller.stream),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: StatementReviewSheet(
                  fileName: '4111XXXXXXXX1234_000000_Retail_NORM.pdf',
                  result: parsed,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // While loading: shows loading state, NEVER the red empty-cards banner.
        expect(find.text('Loading your saved cards\u2026'), findsOneWidget);
        expect(
          find.textContaining('Add at least one credit card first'),
          findsNothing,
        );

        // Emit saved ICICI card -> auto-matches, enables Save, estimates Jan 7, 2027.
        controller.add([savedCard]);
        await tester.pumpAndSettle();

        expect(find.text('Loading your saved cards\u2026'), findsNothing);
        expect(
          find.textContaining('Add at least one credit card first'),
          findsNothing,
        );
        expect(find.textContaining('ICICI Synthetic Coral'), findsOneWidget);
        expect(
          find.text(DueDateUtils.formatFull(DateTime(2027, 1, 7))),
          findsOneWidget,
        );
        expect(
          find.text('Estimated from card due day \u2014 please verify.'),
          findsOneWidget,
        );

        // Saving without editing due date keeps card's saved dueDay (7).
        final saveBtn = find.widgetWithText(FilledButton, 'Save & Update Card');
        expect(tester.widget<FilledButton>(saveBtn).onPressed, isNotNull);
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        final reloaded = await (db.select(db.creditCards)
              ..where((t) => t.id.equals(cardId)))
            .getSingle();
        expect(reloaded.dueDay, 7);
        expect(reloaded.statementDay, 20);
        expect(reloaded.totalDue, 9850.0);

        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.pumpAndSettle();
        await db.close();
      },
    );
  });
}
