import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/core/theme/folio_tactile_theme.dart';
import 'package:folio/core/motion/folio_transitions.dart';
import 'package:folio/core/motion/folio_tactile_ui.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/db/sample_data.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/widgets/upi_pay_sheet.dart';
import 'package:folio/features/shell/home_shell.dart';
import 'package:folio/features/insights/dashboard.dart';
import 'package:folio/features/insights/plot.dart';
import 'package:folio/features/loans/screens/loans_screen.dart';

class _Settings extends AppSettingsNotifier {
  @override
  AppSettingsState build() => const AppSettingsState(remindersEnabled: false);
}

double contrast(Color foreground, Color background) {
  final a = Color.alphaBlend(foreground, background).computeLuminance() + .05;
  final b = background.computeLuminance() + .05;
  return a > b ? a / b : b / a;
}

void main() {
  testWidgets(
    'Light dashboard figures, schedule, utilization and dock clearance',
    (tester) async {
      tester.view.physicalSize = const Size(390, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await SampleData.seed(db);
      await db
          .into(db.standardRecords)
          .insert(
            StandardRecordsCompanion.insert(
              kind: 'window',
              token: 'active',
              at: DateTime.now(),
              paise: const Value(14),
            ),
          );
      for (final amount in [-12300, 45600]) {
        await db
            .into(db.standardRecords)
            .insert(
              StandardRecordsCompanion.insert(
                kind: 'cash',
                token: 'entry$amount',
                at: DateTime.now().add(const Duration(days: 1)),
                payload: const Value('Example'),
                paise: Value(amount),
              ),
            );
      }
      Future<void> show(Widget page) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              appSettingsProvider.overrideWith(_Settings.new),
            ],
            child: MaterialApp(theme: FolioTheme.light(), home: page),
          ),
        );
        await tester.pumpAndSettle();
        final list = tester.widget<ListView>(find.byType(ListView).first);
        expect(
          list.padding!.resolve(TextDirection.ltr).bottom,
          greaterThanOrEqualTo(108),
        );
      }

      await show(const Dashboard());
      final p = FolioTactilePalette.of(tester.element(find.byType(Dashboard)));
      void check(Text text, Color color, Color background) {
        expect(text.style!.color, color, reason: text.data);
        expect(contrast(color, background), greaterThanOrEqualTo(4.5));
      }

      check(
        tester.widget<Text>(find.text('-\u20B9123')),
        p.textPrimary,
        p.surface,
      );
      check(tester.widget<Text>(find.text('+\u20B9456')), p.success, p.surface);
      for (final label in ['Utilization', 'Unbilled', 'Liquid cash']) {
        final column = find
            .ancestor(of: find.text(label), matching: find.byType(Column))
            .first;
        final pair = tester
            .widgetList<Text>(
              find.descendant(of: column, matching: find.byType(Text)),
            )
            .toList();
        expect(pair, hasLength(2));
        check(pair.first, p.textPrimary, p.tile);
        check(pair.last, p.textMuted, p.tile);
      }
      expect(find.text('Next 14 days'), findsOneWidget);
      final titles = find.textContaining(RegExp(r'\u2022\u2022 \d{4}$'));
      expect(titles, findsWidgets);
      for (final title in tester.widgetList<Text>(titles)) {
        check(title, p.textPrimary, p.surface);
      }
      await show(const Dashboard(insights: true));
      final headers = find.textContaining(RegExp(r'\u2022\u2022 \d{4}.*%'));
      expect(headers, findsWidgets);
      for (final header in tester.widgetList<Text>(headers)) {
        check(header, p.textPrimary, p.surface);
      }
      final plot = find.byWidgetPredicate(
        (w) => w is Plot && w.kind == PlotKind.utilization,
      );
      final chart = tester.widget<Plot>(plot);
      chart.onSelect(1);
      await tester.pumpAndSettle();
      final badge = find.textContaining('Total limit');
      check(tester.widget<Text>(badge), p.textPrimary, p.tile);
      final pill =
          tester
                  .widget<Container>(
                    find
                        .ancestor(of: badge, matching: find.byType(Container))
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(pill.color, p.tile);
      expect(pill.border!.top.color, p.surfaceBorder);
      expect(find.byType(SpendLegend), findsOneWidget);
      await show(const LoansScreen());
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
      final closing = db.close();
      await tester.pump(const Duration(milliseconds: 100));
      await closing;
    },
  );

  testWidgets('Pocket paints the selected account above both neighbors', (
    tester,
  ) async {
    for (final active in [0, 1, 2]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: FolioTheme.light(),
          home: Scaffold(
            body: TactileWalletPocketPicker(
              cards: [
                for (var i = 0; i < 3; i++)
                  PocketAccountCard(
                    id: 'sample$i',
                    title: 'Example $i',
                    subtitle: 'Savings',
                    last4: '0000',
                    colors: const [Colors.blue, Colors.black],
                  ),
              ],
              selectedIndex: active,
              onSelected: (_) {},
              primaryActionLabel: 'Use account',
              onPrimaryAction: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final stack = tester.widget<Stack>(
        find.byWidgetPredicate(
          (w) =>
              w is Stack &&
              w.children.any((c) => c.key == const ValueKey('sample0')),
        ),
      );
      final cards = stack.children
          .where((c) => c.key is ValueKey<String>)
          .toList();
      expect(cards, hasLength(3));
      expect(cards.last.key, ValueKey('sample$active'));
    }
  });

  for (final dark in [true, false]) {
    for (final width in [320.0, 360.0, 412.0]) {
      testWidgets(
        'Tactile controls and mixed cash coverage at $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 760);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          await SampleData.seed(db);
          await db
              .into(db.bankAccounts)
              .insert(
                BankAccountsCompanion.insert(
                  bankName: 'Example',
                  accountNickname: 'Unknown',
                  last4: '0008',
                  balanceKnown: const Value(false),
                  currentBalance: const Value(99999),
                ),
              );
          final scope = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              appSettingsProvider.overrideWith(_Settings.new),
            ],
          );
          Future<void> show(Widget widget) async {
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: scope,
                child: MaterialApp(
                  theme: dark ? FolioTheme.dark() : FolioTheme.light(),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: child!,
                  ),
                  home: widget,
                ),
              ),
            );
            await tester.pumpAndSettle();
          }

          Future<void> tap(String label) async {
            final target = find.text(label).last;
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            await tester.tap(target);
            await tester.pumpAndSettle();
          }

          await show(const HomeShell());
          final dock = find.byType(TactilePoppedDock);
          final theme = Theme.of(tester.element(dock));
          expect(theme.brightness, dark ? Brightness.dark : Brightness.light);
          expect(theme.colorScheme.brightness, theme.brightness);
          expect(theme.scaffoldBackgroundColor.a, 1);
          const accent = Color(0xFFFF5C1A);
          final nav = FolioTactilePalette.of(tester.element(dock));
          expect(nav.accent, accent);
          expect(
            contrast(nav.textMuted, nav.dockBackground),
            greaterThanOrEqualTo(4.5),
          );
          final icon = tester.widget<Icon>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('dock_tab_0')),
                  matching: find.byType(Icon),
                )
                .first,
          );
          expect(contrast(icon.color!, accent), greaterThanOrEqualTo(3));
          final tiles = find.descendant(
            of: find.byType(TactileSquircleActionRow),
            matching: find.byType(TactileBounce),
          );
          expect(tiles, findsNWidgets(4));
          for (int i = 0; i < 4; i++) {
            final tile = tiles.at(i);
            final fill =
                (tester
                            .widget<Container>(
                              find
                                  .descendant(
                                    of: tile,
                                    matching: find.byType(Container),
                                  )
                                  .first,
                            )
                            .decoration!
                        as BoxDecoration)
                    .color!;
            expect(
              fill,
              i == 0
                  ? accent
                  : dark
                  ? const Color(0xFF1D1C22)
                  : const Color(0xFFF3EFEA),
            );
            final label = tester.widget<Text>(
              find.descendant(of: tile, matching: find.byType(Text)),
            );
            final symbol = tester.widget<Icon>(
              find.descendant(of: tile, matching: find.byType(Icon)),
            );
            expect(
              contrast(
                label.style!.color!,
                i == 0 ? label.style!.shadows!.first.color : fill,
              ),
              greaterThanOrEqualTo(4.5),
            );
            expect(contrast(symbol.color!, fill), greaterThanOrEqualTo(3));
          }
          expect(find.text('1 unknown'), findsOneWidget);
          expect(
            tester
                .widget<TactileRadialTickGauge>(
                  find.byType(TactileRadialTickGauge),
                )
                .progress,
            greaterThan(0),
          );
          await tap('Add Spend');
          expect(find.byType(TactileCalculatorPad), findsOneWidget);
          await tap('Food');
          await tap('7');
          await tap('Add \u20B97');
          final cash = await (db.select(
            db.standardRecords,
          )..where((r) => r.kind.equals('cash'))).getSingle();
          expect(cash.paise, -700);
          expect(cash.status, 'Food');
          await tap('Transfer');
          expect(find.byType(TactileWalletPocketPicker), findsOneWidget);
          await tap('Use account');
          expect(find.text('To account'), findsOneWidget);
          await tap('Use account');
          await tap('2');
          await tap('Preview \u20B92');
          await tap('Record in ledger');
          expect(find.byType(TactileConfirmationView), findsOneWidget);
          await tap('Done');
          await tap('Wallet');
          expect(find.byType(SlidingPillTrack), findsOneWidget);
          await tester.ensureVisible(find.text('Pay Bill'));
          await tester.pumpAndSettle();
          expect(
            tester.getBottomLeft(find.text('Pay Bill')).dy,
            lessThan(tester.getTopLeft(dock).dy),
          );
          final card = (await db.select(db.creditCards).get()).first;
          await show(
            Scaffold(body: UpiPaySheet(card: card, remainingAmount: 48250)),
          );
          for (final mode in ['Pay Bill', 'Log Payment']) {
            await tap(mode);
            for (final choice in [
              'Full Due \u20B948250',
              'Min Due \u20B92410',
              'Custom',
            ]) {
              await tap(choice);
              expect(
                tester
                    .widget<ChoiceChip>(
                      find.ancestor(
                        of: find.text(choice),
                        matching: find.byType(ChoiceChip),
                      ),
                    )
                    .selected,
                isTrue,
              );
              for (final chip in tester.widgetList<ChoiceChip>(
                find.byType(ChoiceChip),
              )) {
                final color = (chip.label as Text).style!.color!;
                expect(
                  contrast(
                    color,
                    chip.selected
                        ? (chip.label as Text).style!.shadows!.first.color
                        : chip.backgroundColor!,
                  ),
                  greaterThanOrEqualTo(4.5),
                );
              }
            }
            expect(find.byType(TactileRulerSlider), findsOneWidget);
            expect(find.byType(TactileRadialTickGauge), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          scope.dispose();
          await tester.pump(const Duration(milliseconds: 100));
          final closing = db.close();
          await tester.pump(const Duration(milliseconds: 100));
          await closing;
        },
      );
    }
  }
}
