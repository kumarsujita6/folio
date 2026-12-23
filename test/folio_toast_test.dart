import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/core/ui/folio_toast.dart';
import 'package:folio/features/cards/widgets/cash_flow_pill.dart';
import 'package:folio/features/cards/widgets/odometer_amount.dart';
import 'package:folio/core/utils/cash_flow_utils.dart';
import 'package:material_ui/material_ui.dart';

Widget _harness({
  required Widget child,
  bool disableAnimations = false,
  EdgeInsets viewPadding = const EdgeInsets.only(bottom: 24),
  double bottomChromeHeight = 0,
}) {
  return MaterialApp(
    theme: FolioTheme.dark(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        viewPadding: viewPadding,
        disableAnimations: disableAnimations,
      ),
      child: FolioToastInsets(
        bottomChromeHeight: bottomChromeHeight,
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  tearDown(FolioToast.dismissAll);

  group('FolioToast floating pills', () {
    testWidgets(
      'renders success, error, and info pills above safe-area and dock inset',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          _harness(
            viewPadding: const EdgeInsets.only(bottom: 28),
            bottomChromeHeight: 170,
            child: Builder(
              builder: (c) {
                ctx = c;
                return const SizedBox.expand();
              },
            ),
          ),
        );

        FolioToast.success(ctx, 'Copied \u20B912,500');
        await tester.pumpAndSettle();

        expect(find.text('Copied \u20B912,500'), findsOneWidget);
        final toastBottom =
            tester.getBottomLeft(find.text('Copied \u20B912,500')).dy;
        // Must float strictly above 28 (safe area) + 170 (nav + dock) = 198 from bottom (800 - 198 = 602).
        expect(toastBottom, lessThan(800 - 198));

        FolioToast.error(ctx, 'Could not unlock PDF');
        await tester.pumpAndSettle();
        expect(find.text('Could not unlock PDF'), findsOneWidget);

        FolioToast.info(ctx, 'No new SMS alerts');
        await tester.pumpAndSettle();
        expect(find.text('No new SMS alerts'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'stacks up to 3 toasts cleanly and tucks older toasts behind the front pill',
      (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(
          _harness(
            child: Builder(
              builder: (c) {
                ctx = c;
                return const SizedBox.expand();
              },
            ),
          ),
        );

        FolioToast.info(ctx, 'First pill');
        await tester.pumpAndSettle();
        FolioToast.warning(ctx, 'Second pill');
        await tester.pumpAndSettle();
        FolioToast.success(ctx, 'Third pill');
        await tester.pumpAndSettle();
        FolioToast.info(ctx, 'Fourth pill');
        await tester.pumpAndSettle();

        expect(find.text('Fourth pill'), findsOneWidget);
        expect(find.text('Third pill'), findsOneWidget);
        expect(find.text('Second pill'), findsOneWidget);
        // Max 3 visible simultaneously — oldest evicted.
        expect(find.text('First pill'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('supports horizontal swipe-to-dismiss', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      );

      FolioToast.success(ctx, 'Swipe me sideways');
      await tester.pumpAndSettle();
      expect(find.text('Swipe me sideways'), findsOneWidget);

      await tester.drag(find.text('Swipe me sideways'), const Offset(160, 0));
      await tester.pumpAndSettle();

      expect(find.text('Swipe me sideways'), findsNothing);
    });

    testWidgets('supports downward swipe-to-dismiss', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      );

      FolioToast.info(ctx, 'Swipe me down');
      await tester.pumpAndSettle();
      expect(find.text('Swipe me down'), findsOneWidget);

      await tester.drag(find.text('Swipe me down'), const Offset(0, 80));
      await tester.pumpAndSettle();

      expect(find.text('Swipe me down'), findsNothing);
    });

    testWidgets('auto-dismisses after default 2.8s timer', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      );

      FolioToast.success(ctx, 'Auto dismiss pill');
      await tester.pump();
      expect(find.text('Auto dismiss pill'), findsOneWidget);

      // Still visible before timeout
      await tester.pump(const Duration(milliseconds: 2200));
      expect(find.text('Auto dismiss pill'), findsOneWidget);

      // Dismissed after 2.8s + 160ms exit
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.text('Auto dismiss pill'), findsNothing);
    });

    testWidgets('invokes action callback and dismisses toast on tap',
        (tester) async {
      var tapped = false;
      late BuildContext ctx;
      await tester.pumpWidget(
        _harness(
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      );

      FolioToast.info(
        ctx,
        'Card marked paid',
        actionLabel: 'Undo',
        onAction: () => tapped = true,
      );
      await tester.pumpAndSettle();

      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
      expect(find.text('Card marked paid'), findsNothing);
    });

    testWidgets('works cleanly with disableAnimations: true', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _harness(
          disableAnimations: true,
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      );

      FolioToast.warning(ctx, 'Reduced motion toast');
      await tester.pump();
      expect(find.text('Reduced motion toast'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 3000));
      await tester.pump();
      expect(find.text('Reduced motion toast'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('degrades gracefully when called outside an Overlay',
        (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(() => FolioToast.success(ctx, 'No overlay here'), returnsNormally);
      expect(tester.takeException(), isNull);
    });
  });

  group('Typography, tabular figures & migration guards', () {
    testWidgets('OdometerAmount and CashFlowPill apply tabularFigures()',
        (tester) async {
      const summary = CashFlowSummary(
        totalCardDue: 12000,
        totalCardPaid: 2000,
        remainingCardDue: 10000,
        totalLoanDue: 5000,
        totalLoanPaid: 0,
        remainingLoanDue: 5000,
        totalBankBalance: 40000,
        unpaidCardCount: 1,
        unpaidLoanCount: 1,
      );

      await tester.pumpWidget(
        _harness(
          disableAnimations: true,
          child: Column(
            children: [
              const OdometerAmount(
                amount: 15000,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),
              const CashFlowPill(summary: summary),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final odoText = tester.widget<Text>(find.textContaining('15,000'));
      expect(
        odoText.style?.fontFeatures
            ?.any((f) => f.feature == 'tnum' && f.value == 1),
        isTrue,
      );

      final pillText = tester.widget<Text>(find.textContaining('Covered'));
      expect(
        pillText.style?.fontFeatures
            ?.any((f) => f.feature == 'tnum' && f.value == 1),
        isTrue,
      );
    });

    test('lib/ contains zero showSnackBar calls and zero google_fonts imports',
        () {
      final violations = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final text = entity.readAsStringSync();
        if (text.contains('showSnackBar(')) {
          violations.add('${entity.path}: contains showSnackBar(');
        }
        if (text.contains('google_fonts')) {
          violations.add('${entity.path}: contains google_fonts');
        }
      }
      final pubspec = File('pubspec.yaml').readAsStringSync();
      if (pubspec.contains('google_fonts')) {
        violations.add('pubspec.yaml: contains google_fonts');
      }
      expect(
        violations,
        isEmpty,
        reason: 'Migration violations found:\n${violations.join('\n')}',
      );
    });

    test('Inter local font assets and OFL.txt license are bundled offline', () {
      for (final file in const [
        'assets/fonts/Inter-Regular.ttf',
        'assets/fonts/Inter-Medium.ttf',
        'assets/fonts/Inter-SemiBold.ttf',
        'assets/fonts/Inter-Bold.ttf',
        'assets/fonts/OFL.txt',
      ]) {
        expect(File(file).existsSync(), isTrue, reason: 'Missing $file');
      }
    });
  });
}
