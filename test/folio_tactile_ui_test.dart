import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/motion/folio_tactile_ui.dart';
import 'package:folio/core/motion/folio_transitions.dart';
import 'package:folio/core/theme/folio_tactile_theme.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/core/ui/account_picker.dart';
import 'package:folio/core/ui/money_controls.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/db/sample_data.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/widgets/upi_pay_sheet.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05;
  final y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}

void checkAccentLabel(TextStyle style, Color fill) {
  expect(fill, const Color(0xFFFF5C1A));
  expect(style.color, Colors.white);
  // Brand white/orange clears the 3:1 graphics threshold only. Require
  // contrasting edges around small text in all four directions.
  expect(contrast(style.color!, fill), greaterThanOrEqualTo(3));
  expect(style.shadows, hasLength(4));
  for (final shadow in style.shadows!) {
    expect(contrast(style.color!, shadow.color), greaterThanOrEqualTo(4.5));
    expect(shadow.blurRadius, 0);
  }
}

void main() {
  for (final dark in [false, true]) {
    final brightness = dark ? Brightness.dark : Brightness.light;
    final theme = dark ? FolioTheme.dark() : FolioTheme.light();
    final palette = dark ? FolioTactilePalette.dark : FolioTactilePalette.light;
    final p = theme.extension<FolioTactilePalette>()!;

    testWidgets(
      'Rendered action, navigation and payment colors in $brightness',
      (tester) async {
        expect(theme.brightness, brightness);
        expect(theme.colorScheme.brightness, brightness);
        expect(theme.scaffoldBackgroundColor, palette.canvas);
        expect(theme.colorScheme.primary, palette.accent);
        expect(
          contrast(p.operatorText, p.operatorTile),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrast(p.textDecimal, p.canvas), greaterThanOrEqualTo(3));
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  TactileSquircleActionRow(
                    items: [
                      for (final name in [
                        'Pay Bill',
                        'Add Spend',
                        'Transfer',
                        'Import PDF',
                      ])
                        TactileActionItem(
                          icon: Icons.add,
                          label: name,
                          isPrimary: name == 'Pay Bill',
                          onTap: () {},
                        ),
                    ],
                  ),
                  TactilePoppedDock(
                    tabs: const [
                      TactileDockTab(icon: Icons.home, label: 'Overview'),
                      TactileDockTab(
                        icon: Icons.wallet,
                        label: 'Wallet',
                        badgeCount: 3,
                      ),
                      TactileDockTab(icon: Icons.money, label: 'Money'),
                      TactileDockTab(icon: Icons.timeline, label: 'Insights'),
                    ],
                    selectedIndex: 0,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        );
        TextStyle style(String name) =>
            tester.widget<Text>(find.text(name)).style!;
        checkAccentLabel(style('Pay Bill'), p.accent);
        for (final name in ['Add Spend', 'Transfer', 'Import PDF']) {
          expect(
            contrast(style(name).color!, p.tile),
            greaterThanOrEqualTo(4.5),
          );
        }
        expect(
          contrast(style('Wallet').color!, p.dockBackground),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(style('3').color!, p.danger),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(
            tester.widget<Icon>(find.byIcon(Icons.home)).color!,
            p.accent,
          ),
          greaterThanOrEqualTo(3),
        );

        final db = AppDatabase.forTesting(NativeDatabase.memory());
        await SampleData.seed(db);
        final card = (await db.select(db.creditCards).get()).first;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: theme,
              home: Scaffold(
                body: UpiPaySheet(card: card, remainingAmount: 48250),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final name in ['Full Due', 'Min Due', 'Custom']) {
          await tester.tap(find.textContaining(name));
          await tester.pumpAndSettle();
          final chip = tester
              .widgetList<ChoiceChip>(find.byType(ChoiceChip))
              .singleWhere((chip) => chip.selected);
          expect((chip.label as Text).data, startsWith(name));
          checkAccentLabel((chip.label as Text).style!, chip.selectedColor!);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));
        final closing = db.close();
        await tester.pump(const Duration(milliseconds: 100));
        await closing;
      },
    );

    for (final width in [320.0, 360.0, 412.0]) {
      testWidgets('Reduced motion at $width dp in $brightness', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 720);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TactileBalanceHero(
                      label: 'Safe to spend',
                      value: 1234567.89,
                      wholeText: '\u20B912,34,567',
                      decimalText: '.89',
                      pillLabel: 'Example Savings \u00B7 Second Example Bank',
                      pillIcon: Icons.wallet,
                      onInfoTap: () {},
                      onPillTap: () {},
                    ),
                    const TactileRadialTickGauge(
                      progress: .75,
                      showCoinTip: true,
                    ),
                    TactileRulerSlider(
                      min: 0,
                      max: 1000,
                      value: 750,
                      onChanged: (_) {},
                    ),
                    TactileWalletPocketPicker(
                      cards: const [
                        PocketAccountCard(
                          id: 'sample',
                          title: 'Example',
                          subtitle:
                              'Synthetic savings account with a long name',
                          last4: '0000',
                          colors: [Colors.blue, Colors.black],
                        ),
                      ],
                      selectedIndex: 0,
                      onSelected: (_) {},
                      primaryActionLabel: 'Use account',
                      onPrimaryAction: () {},
                    ),
                    TactileCalculatorPad(
                      onDigit: (_) {},
                      onBackspace: () {},
                      onOperator: (_) {},
                    ),
                    for (final style in ConfirmationStyle.values)
                      TactileConfirmationView(
                        style: style,
                        eyebrow: 'Recorded',
                        amountText: '\u20B9750.00',
                        subtitle: 'Example',
                        onDone: () {},
                        progress: .75,
                        metrics: const [
                          ConfirmationMetric(
                            label: 'Remaining',
                            value: '\u20B91,23,45,678.90',
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('\u20B912,34,567.89'), findsOneWidget);
        expect(find.byType(TactileConfirmationView), findsNWidgets(2));
        expect(find.text('Done'), findsNWidgets(2));
        expect(find.text('75%'), findsNWidgets(3));
        expect(find.text('\u00F7'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Live arithmetic rounds to paise and blocks invalid handoffs', (
    tester,
  ) async {
    final amount = TextEditingController();
    addTearDown(amount.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, refresh) => MoneyControls(
              controller: amount,
              limit: 0,
              onChanged: () => refresh(() {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> enter(String keys) async {
      for (final key in keys.split('')) {
        await tester.tap(find.text(key));
        await tester.pumpAndSettle();
      }
    }

    await enter('1.01+2');
    expect(amount.text, '3.01');
    await enter('-1\u00D73');
    expect(amount.text, '6.03');
    await enter('\u00F72');
    expect(amount.text, '3.02');
    await enter('\u00F70');
    expect(amount.text, isEmpty);
    expect(find.text('Cannot divide by zero'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    await enter('2');
    expect(amount.text, '1.51');
  });

  testWidgets(
    'Selecting a bank tucks the card, checks the clasp and returns one id',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await SampleData.seed(db);
      final banks = await db.select(db.bankAccounts).get();
      int? picked;
      await tester.pumpWidget(
        MaterialApp(
          theme: FolioTheme.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => picked = await pickAccount(
                  context,
                  banks,
                  title: 'Paid from',
                ),
                child: const Text('Select'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      PocketLinkPhase phase() => tester
          .widget<TactileWalletPocketPicker>(
            find.byType(TactileWalletPocketPicker),
          )
          .phase;
      expect(phase(), PocketLinkPhase.idle);
      await tester.tap(find.text('Use account'));
      await tester.pump();
      expect(phase(), PocketLinkPhase.connecting);
      await tester.pump(const Duration(milliseconds: 370));
      expect(phase(), PocketLinkPhase.linked);
      expect(picked, isNull);
      await tester.pump(const Duration(milliseconds: 440));
      await tester.pumpAndSettle();
      expect(picked, banks.first.id);
      expect(find.byType(TactileWalletPocketPicker), findsNothing);
      await db.close();
    },
  );

  test('Smooth route covers the previous page', () {
    final route = FolioSmoothRoute<void>(builder: (_) => const SizedBox());
    expect(route.opaque, isTrue);
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 240));
  });

  test('Launcher manifest, adaptive layers and legacy PNG dimensions', () {
    const main = 'android/app/src/main';
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    expect(manifest, contains('android:roundIcon="@mipmap/ic_launcher_round"'));
    for (final name in ['ic_launcher', 'ic_launcher_round']) {
      final adaptive = File('$main/res/mipmap-anydpi-v26/$name.xml')
          .readAsStringSync();
      for (final layer in ['background', 'foreground', 'monochrome']) {
        final id = 'ic_launcher_$layer';
        expect(adaptive, contains('@drawable/$id'));
        final vector = File('$main/res/drawable/$id.xml').readAsStringSync();
        expect(vector, contains('android:width="108dp"'));
        expect(vector, contains('android:height="108dp"'));
        expect(vector, contains('android:pathData='));
      }
      for (final pair in {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      }.entries) {
        final bytes = File('$main/res/mipmap-${pair.key}/$name.png')
            .readAsBytesSync();
        final header = ByteData.sublistView(bytes);
        expect(header.getUint32(0), 0x89504e47);
        expect(header.getUint32(16), pair.value);
        expect(header.getUint32(20), pair.value);
      }
    }
  });
}
