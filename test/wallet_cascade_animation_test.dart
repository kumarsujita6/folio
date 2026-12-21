import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/screens/cards_home_screen.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSettingsService extends SettingsService {
  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.dark;
  @override
  Future<bool> readBiometricEnabled() async => false;
  @override
  Future<bool> readRemindersEnabled() async => false;
  @override
  Future<bool> readAiEnabled() async => false;
  @override
  Future<String?> readGeminiApiKey() async => null;
  @override
  Future<String> readGeminiModel() async => SettingsService.defaultGeminiModel;
  @override
  Future<bool> readPersistAiChat() async => false;
  @override
  Future<bool> readSmsSyncEnabled() async => false;
  @override
  Future<bool> readImapEnabled() async => false;
  @override
  Future<String> readImapHost() async => SettingsService.defaultImapHost;
  @override
  Future<String?> readImapEmail() async => null;
  @override
  Future<String?> readImapAppPassword() async => null;
  @override
  Future<DateTime?> readImapLastSyncAt() async => null;
}

class _FakePlatformService extends PlatformChannelService {
  @override
  Future<bool> getAllowScreenshots() async => false;
  @override
  Future<String> getNfcStatus() async => 'unavailable';
  @override
  Future<List<UpiAppInfo>> getInstalledUpiApps() async => const [];
  @override
  Future<bool> hasSmsPermission() async => false;
}

Future<({AppDatabase db, ProviderContainer container, List<int> cardIds})>
    _seedWallet(
  WidgetTester tester, {
  bool disableAnimations = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final db = AppDatabase.forTesting(NativeDatabase.memory());

  final c1 = await db.into(db.creditCards).insert(
        CreditCardsCompanion.insert(
          bankName: 'HDFC',
          cardName: 'Unpaid Alpha',
          last4: '1111',
          statementDay: 19,
          dueDay: 8,
          totalDue: const Value(4200.0),
          minDue: const Value(500.0),
          isPaidThisCycle: const Value(false),
          skinId: const Value('midnight_cyber'),
          sortOrder: const Value(0),
        ),
      );
  final c2 = await db.into(db.creditCards).insert(
        CreditCardsCompanion.insert(
          bankName: 'Axis',
          cardName: 'Unpaid Beta',
          last4: '2222',
          statementDay: 12,
          dueDay: 2,
          totalDue: const Value(1850.0),
          minDue: const Value(250.0),
          isPaidThisCycle: const Value(false),
          skinId: const Value('crimson_silk'),
          sortOrder: const Value(1),
        ),
      );
  final c3 = await db.into(db.creditCards).insert(
        CreditCardsCompanion.insert(
          bankName: 'ICICI',
          cardName: 'Paid Gamma',
          last4: '3333',
          statementDay: 20,
          dueDay: 7,
          totalDue: const Value(0.0),
          minDue: const Value(0.0),
          isPaidThisCycle: const Value(true),
          skinId: const Value('terracotta_glow'),
          sortOrder: const Value(2),
        ),
      );

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      settingsServiceProvider.overrideWithValue(_FakeSettingsService()),
      platformChannelProvider.overrideWithValue(_FakePlatformService()),
      notificationServiceProvider.overrideWithValue(NotificationService()),
    ],
  );

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: disableAnimations
            ? MediaQuery(
                data: MediaQueryData(
                  size: size,
                  disableAnimations: true,
                ),
                child: const CardsHomeScreen(),
              )
            : const CardsHomeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  return (db: db, container: container, cardIds: [c1, c2, c3]);
}

Future<void> _disposeWallet(
  WidgetTester tester,
  AppDatabase db,
  ProviderContainer container,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  container.dispose();
  await tester.pumpAndSettle();
  await db.close();
}

void main() {
  group('Samsung Wallet-style Interactive Cascade Card Stack', () {
    testWidgets(
      'upward drag on hero card scrolls page normally without expanding cascade',
      (tester) async {
        final env = await _seedWallet(tester, size: const Size(360, 720));

        final listFinder = find.byType(ListView).first;
        final scrollable = tester.state<ScrollableState>(
          find
              .descendant(of: listFinder, matching: find.byType(Scrollable))
              .first,
        );
        final before = scrollable.position.pixels;

        final heroCenter = tester.getCenter(find.text('Unpaid Alpha').first);
        await tester.dragFrom(heroCenter, const Offset(0, -240));
        await tester.pumpAndSettle();

        expect(scrollable.position.pixels, greaterThan(before + 40));
        expect(find.byKey(const ValueKey('cascade_close_btn')), findsNothing);
        expect(tester.takeException(), isNull);

        await _disposeWallet(tester, env.db, env.container);
      },
    );

    testWidgets(
      'pull-down at top and 1-tap triggers expand cascade with distinct vertical positions',
      (tester) async {
        final env = await _seedWallet(tester);

        // 1. Pull down on the hero card while scroll offset == 0
        final heroCenter = tester.getCenter(find.text('Unpaid Alpha').first);
        await tester.dragFrom(heroCenter, const Offset(0, 150));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('cascade_close_btn')), findsOneWidget);

        // Assert all 3 cards appear at distinct vertical positions (top_0 < top_1 < top_2).
        final tops = env.cardIds
            .map((id) =>
                tester.getTopLeft(find.byKey(ValueKey('cascade_card_$id'))).dy)
            .toList()
          ..sort();
        expect(tops.length, 3);
        expect(tops[0], lessThan(tops[1] - 40));
        expect(tops[1], lessThan(tops[2] - 40));

        // Close via top-right close icon
        await tester.tap(find.byKey(const ValueKey('cascade_close_btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('cascade_close_btn')), findsNothing);

        // 2. 1-tap All Cards (N) pill trigger
        await tester.tap(find.byKey(const ValueKey('all_cards_stack_btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('cascade_close_btn')), findsOneWidget);

        // Close again and test 1-tap peeking top-edge rim trigger
        await tester.tap(find.byKey(const ValueKey('cascade_close_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('stack_peek_trigger')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('cascade_close_btn')), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _disposeWallet(tester, env.db, env.container);
      },
    );

    testWidgets(
      'tapping peeking Paid card while on TOTAL DUE switches filter to ALL and collapses to hero + tray',
      (tester) async {
        final env = await _seedWallet(tester);
        final paidCardId = env.cardIds[2];

        expect(
          env.container.read(cardsFilterProvider),
          CardsFilterMode.totalDue,
        );

        await tester.tap(find.byKey(const ValueKey('all_cards_stack_btn')));
        await tester.pumpAndSettle();

        // Tap the peeking Paid Gamma card header strip (top edge is unobstructed).
        final paidCardTop =
            tester.getTopLeft(find.byKey(ValueKey('cascade_card_$paidCardId')));
        await tester.tapAt(paidCardTop + const Offset(80, 24));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('cascade_close_btn')), findsNothing);
        expect(
          env.container.read(cardsFilterProvider),
          CardsFilterMode.allAccounts,
        );
        expect(env.container.read(selectedCardIdProvider), paidCardId);
        expect(find.text('Paid Gamma'), findsOneWidget);
        // Attached action tray is unfolded and visible (Log button + card action bar).
        expect(find.text('Log'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _disposeWallet(tester, env.db, env.container);
      },
    );

    testWidgets(
      'system back collapses expanded cascade without popping CardsHomeScreen',
      (tester) async {
        final env = await _seedWallet(tester);

        await tester.tap(find.byKey(const ValueKey('all_cards_stack_btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('cascade_close_btn')), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('cascade_close_btn')), findsNothing);
        expect(find.byType(CardsHomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _disposeWallet(tester, env.db, env.container);
      },
    );

    testWidgets(
      'reduced motion (disableAnimations: true) expands, switches cards, and collapses cleanly',
      (tester) async {
        final env = await _seedWallet(tester, disableAnimations: true);
        final betaId = env.cardIds[1];

        await tester.tap(find.byKey(const ValueKey('all_cards_stack_btn')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('cascade_close_btn')), findsOneWidget);

        final betaTop =
            tester.getTopLeft(find.byKey(ValueKey('cascade_card_$betaId')));
        await tester.tapAt(betaTop + const Offset(80, 24));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('cascade_close_btn')), findsNothing);
        expect(env.container.read(selectedCardIdProvider), betaId);
        expect(find.text('Unpaid Beta'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _disposeWallet(tester, env.db, env.container);
      },
    );
  });
}