import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:folio/core/motion/folio_tactile_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/core/ui/folio_floating_dock.dart';
import 'package:folio/core/ui/privacy_curtain.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/db/sample_data.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/widgets/upi_pay_sheet.dart';
import 'package:folio/features/insights/plot.dart';
import 'package:folio/features/insights/portfolio.dart';
import 'package:folio/features/shell/home_shell.dart';
import 'package:folio/features/standard/planning.dart';
import 'package:folio/features/statements/parser/transaction_extractor.dart';
import 'package:material_ui/material_ui.dart';

class _Settings extends AppSettingsNotifier {
  @override
  AppSettingsState build() => const AppSettingsState(remindersEnabled: false);
}

void main() {
  test(
    'no cash data differs from zero and overdue obligations hit today',
    () async {
      final now = DateTime(2030, 2, 26);
      final empty = Portfolio(today: now);
      expect(empty.buffer, isNull);
      expect(empty.runway, List.filled(31, 0));
      expect(empty.utilization, isNull);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: 'Test',
              accountNickname: 'Test',
              last4: '0001',
            ),
          );
      await db
          .into(db.creditCards)
          .insert(
            CreditCardsCompanion.insert(
              bankName: 'Test',
              cardName: 'Test',
              last4: '0002',
              statementDay: 1,
              dueDay: 20,
              activeStatementDate: Value(DateTime(2030, 2)),
              activeDueDate: Value(DateTime(2030, 2, 20)),
              totalDue: const Value(12.34),
              paidAmount: const Value(2.33),
              creditLimit: const Value(100),
            ),
          );
      await db
          .into(db.loans)
          .insert(
            LoansCompanion.insert(
              lenderName: 'Test',
              loanName: 'Test',
              emiDay: 31,
              totalEmis: 3,
              emiAmount: const Value(9.99),
            ),
          );
      final p = Portfolio(
        today: now,
        banks: await db.select(db.bankAccounts).get(),
        cards: await db.select(db.creditCards).get(),
        loans: await db.select(db.loans).get(),
      );
      expect(p.buffer, -2000);
      expect(p.runway.first, -1001);
      expect(p.runway[2], -2000);
      expect(p.runway.last, -2000);
      expect(p.blocked, 1001);
    },
  );
  test('foreign quote is excluded until the posted INR amount is present', () {
    final rows = StatementTransactionExtractor.extract(
      '01/04/2030  Synthetic Merchant USD 10.00\n02/04/2030  Synthetic Merchant USD 10.00 INR 855.30',
    );
    expect(rows.single.amount, 855.30);
  });
  testWidgets(
    '360dp reduced motion overview, linked tabs, charts and payment selector',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await SampleData.seed(db);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appSettingsProvider.overrideWith(_Settings.new),
        ],
      );
      final p = Portfolio(
        today: DateTime.now(),
        cards: await db.select(db.creditCards).get(),
        rows: await db.select(db.cardTransactions).get(),
      );
      expect(p.categories.length, 6);
      expect(p.fees, isNotEmpty);
      expect(p.periods.every((e) => e.spend > 0), isTrue);
      Future<void> show(Widget page) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: FolioTheme.dark(),
              builder: (ctx, child) => MediaQuery(
                data: MediaQuery.of(ctx).copyWith(disableAnimations: true),
                child: child!,
              ),
              home: page,
            ),
          ),
        );
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 4),
        );
      }

      Future<void> tap(String text) async {
        await tester.tap(find.text(text).last);
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 4),
        );
      }

      await show(const HomeShell());
      await tester.scrollUntilVisible(
        find.text('Next 30 days'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Next 30 days'), findsOneWidget);
      await tap('Insights');
      expect(find.text('30-day runway'), findsOneWidget);
      await tester.tapAt(tester.getCenter(find.byType(Plot).first));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 4),
      );
      for (int i = 0; i < 8; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -380));
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 4),
        );
      }
      expect(find.text('Fees and charges'), findsOneWidget);
      await tap('Money');
      await tap('Loans');
      await tap('Wallet');
      final dockTop = tester.getTopLeft(find.byType(FolioFloatingDock)).dy;
      for (final label in ['Pay Bill', 'Mark Paid']) {
        final action = find.text(label);
        expect(action.hitTestable(), findsOneWidget);
        expect(tester.getBottomLeft(action).dy, lessThan(dockTop));
      }
      await tap('Overview');
      expect(tester.takeException(), isNull);
      await show(
        Scaffold(
          body: UpiPaySheet(card: p.cards.first, remainingAmount: 48250),
        ),
      );
      await tap('Min Due \u20B92410');
      expect(find.bySemanticsLabel('\u20B92,410.00'), findsOneWidget);
      await tap('Custom');
      await tap('Use keypad');
      for (final key in ['3', '4', '.', '5', '6']) {
        await tester.ensureVisible(find.text(key).last);
        await tap(key);
      }
      await tester.ensureVisible(find.text('Log Payment'));
      await tester.pumpAndSettle();
      await tester.pump();
      expect(find.text('Pay \u20B934.56'), findsOneWidget);
      await tap('Log Payment');
      expect(find.bySemanticsLabel('\u20B934.56'), findsOneWidget);
      expect(find.text('Record payment'), findsOneWidget);
      await tester.ensureVisible(find.text('No bank deduction'));
      await tester.pumpAndSettle();
      await tap('No bank deduction');
      await tester.tap(find.bySemanticsLabel(RegExp(r'HDFC Bank 4821')));
      await tester.pumpAndSettle();
      await tap('Use account');
      expect(find.textContaining('4821'), findsWidgets);
      await tester.ensureVisible(find.text('Record payment'));
      await tester.pumpAndSettle();
      await tap('Record payment');
      await tester.tap(find.textContaining('Record missing debit'));
      await tester.pumpAndSettle();
      expect(find.byType(TactileConfirmationView), findsOneWidget);
      expect(find.text('\u20B934.56'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(milliseconds: 100));
      final closing = db.close();
      await tester.pump(const Duration(milliseconds: 100));
      await closing;
    },
  );

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets(
      'Savings keypad and ruler update only the selected goal at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        await db
            .into(db.standardRecords)
            .insert(
              StandardRecordsCompanion.insert(
                kind: 'goal',
                token: 'sample',
                at: DateTime.now(),
                payload: const Value('Test goal'),
                owner: const Value('1000'),
                paise: const Value(10000),
              ),
            );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: width == 360 ? FolioTheme.dark() : FolioTheme.light(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
              home: const Planning(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.textContaining('Test goal'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        Future<void> tap(String label) async {
          await tester.ensureVisible(find.text(label));
          await tester.pumpAndSettle();
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
        }

        await tap('Contribute');
        await tester.drag(
          find.byType(TactileRulerSlider),
          const Offset(-100, 0),
        );
        await tester.pumpAndSettle();
        expect(find.text('Save \u20B90'), findsNothing);
        await tap('Use keypad');
        final digits = tester
            .widget<TactileRollingAmount>(find.byType(TactileRollingAmount))
            .value
            .toInt()
            .toString();
        await tester.ensureVisible(find.byIcon(Icons.backspace_outlined));
        await tester.pumpAndSettle();
        for (int i = 0; i < digits.length; i++) {
          await tester.tap(find.byIcon(Icons.backspace_outlined));
          await tester.pumpAndSettle();
        }
        await tap('2');
        await tap('5');
        await tap('Save \u20B925');
        expect(
          tester
              .widget<TactileConfirmationView>(
                find.byType(TactileConfirmationView),
              )
              .progress,
          .35,
        );
        await tap('Done');
        expect((await db.select(db.standardRecords).getSingle()).owner, '3500');
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();
        await tap('Contribute');
        await tap('Withdraw');
        await tap('Use keypad');
        await tap('4');
        await tap('0');
        expect(find.text('Exceeds your savings'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Withdraw \u20B940'),
              )
              .onPressed,
          isNull,
        );
        await tester.ensureVisible(find.byIcon(Icons.backspace_outlined));
        await tester.tap(find.byIcon(Icons.backspace_outlined));
        await tester.pumpAndSettle();
        await tap('Withdraw \u20B94');
        final receipt = tester.widget<TactileConfirmationView>(
          find.byType(TactileConfirmationView),
        );
        expect(receipt.style, ConfirmationStyle.savingsCoins);
        expect(receipt.progress, .31);
        await tap('Done');
        expect((await db.select(db.standardRecords).getSingle()).owner, '3100');
        expect(await db.select(db.bankTransactions).get(), isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));
        final closing = db.close();
        await tester.pump(const Duration(milliseconds: 100));
        await closing;
      },
    );
  }
  for (final width in [320.0, 360.0, 412.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        '15 Overview empty and populated at $width dp dark=$dark with large text',
        (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          final container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              appSettingsProvider.overrideWith(_Settings.new),
            ],
          );
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: dark ? FolioTheme.dark() : FolioTheme.light(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations: true,
                    textScaler: const TextScaler.linear(1.45),
                  ),
                  child: child!,
                ),
                home: const HomeShell(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Try demo'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await SampleData.seed(db);
          await tester.pump(const Duration(milliseconds: 200));
          await tester.pumpAndSettle();
          expect(find.byType(TactileRollingAmount), findsOneWidget);
          expect(find.byType(TactileSquircleActionRow), findsOneWidget);
          expect(find.byType(TactileRadialTickGauge), findsOneWidget);
          expect(find.byType(TactilePoppedDock), findsOneWidget);
          expect(
            tester.getBottomLeft(find.byType(ListView).first).dy,
            lessThan(tester.getTopLeft(find.byType(FolioFloatingDock)).dy),
          );
          hiddenVault.value = true;
          await tester.pump();
          expect(find.byType(TactileRollingAmount), findsNothing);
          expect(find.text('\u2022\u2022\u2022\u2022'), findsOneWidget);
          hiddenVault.value = false;
          await tester.pump();
          await tester.drag(find.byType(ListView).first, const Offset(0, -480));
          await tester.pumpAndSettle();
          expect(find.text('Try demo'), findsNothing);
          await tester.scrollUntilVisible(
            find.text('See calculation'),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('See calculation'), findsOneWidget);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await tester.pump(const Duration(milliseconds: 100));
          final closing = db.close();
          await tester.pump(const Duration(milliseconds: 100));
          await closing;
        },
      );
    }
  }
}
