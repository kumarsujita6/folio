import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/core/ui/folio_bubble_switch.dart';
import 'package:folio/core/ui/folio_floating_dock.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/screens/cards_home_screen.dart';
import 'package:folio/features/settings/screens/settings_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_500.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSettingsService extends SettingsService {
  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.dark;
  @override
  Future<bool> readBiometricEnabled() async => false;
  @override
  Future<bool> readRemindersEnabled() async => false;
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

void main() {
  group('FolioFloatingDock', () {
    testWidgets('switches tabs smoothly with spring glide and renders badges',
        (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: FolioTheme.dark(),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FolioFloatingDock(
                    selectedIndex: selected,
                    onSelected: (i) => setState(() => selected = i),
                    items: const [
                      FolioDockItem(
                        icon: LucideIcons.creditCard,
                        activeIcon: LucideIcons500.creditCard,
                        label: 'Cards',
                        badgeCount: 5,
                      ),
                      FolioDockItem(
                        icon: LucideIcons.receiptIndianRupee,
                        activeIcon: LucideIcons500.receiptIndianRupee,
                        label: 'Loans',
                        badgeCount: 12,
                      ),
                      FolioDockItem(
                        icon: LucideIcons.landmark,
                        activeIcon: LucideIcons500.landmark,
                        label: 'Banks',
                      ),
                      FolioDockItem(
                        icon: LucideIcons.settings,
                        activeIcon: LucideIcons500.settings,
                        label: 'Settings',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('5'), findsOneWidget);
      expect(find.text('9+'), findsOneWidget);
      expect(selected, 0);

      await tester.tap(find.byKey(const ValueKey('dock_tab_2')));
      await tester.pumpAndSettle();
      expect(selected, 2);

      await tester.tap(find.byKey(const ValueKey('dock_tab_3')));
      await tester.pumpAndSettle();
      expect(selected, 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('handles disableAnimations: true cleanly', (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: FolioTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              disableAnimations: true,
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: Center(
                  child: FolioFloatingDock(
                    selectedIndex: selected,
                    onSelected: (i) => setState(() => selected = i),
                    items: const [
                      FolioDockItem(
                        icon: LucideIcons.creditCard,
                        activeIcon: LucideIcons500.creditCard,
                        label: 'Cards',
                      ),
                      FolioDockItem(
                        icon: LucideIcons.settings,
                        activeIcon: LucideIcons500.settings,
                        label: 'Settings',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('dock_tab_1')));
      await tester.pump();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('FolioBubbleSwitch', () {
    testWidgets('toggles cleanly under normal spring animations',
        (tester) async {
      var value = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: FolioTheme.dark(),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Center(
                child: FolioBubbleSwitch(
                  value: value,
                  onChanged: (next) => setState(() => value = next),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FolioBubbleSwitch));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(value, isTrue);

      await tester.tap(find.byType(FolioBubbleSwitch));
      await tester.pumpAndSettle();
      expect(value, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('toggles instantly with disableAnimations: true',
        (tester) async {
      var value = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: FolioTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              disableAnimations: true,
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: Center(
                  child: FolioBubbleSwitch(
                    value: value,
                    onChanged: (next) => setState(() => value = next),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FolioBubbleSwitch));
      await tester.pump();
      expect(value, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('v1.0.0 explicit removals & above-the-fold layout', () {
    testWidgets('Settings omits green vault disclaimer banner and uses human copy',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          settingsServiceProvider.overrideWithValue(_FakeSettingsService()),
          platformChannelProvider.overrideWithValue(_FakePlatformService()),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: FolioTheme.dark(),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Removed disclaimer banner must be absent.
      expect(find.textContaining('Local-First \u00B7 Encrypted Vault'), findsNothing);
      expect(find.textContaining('No ads \u00B7 No analytics'), findsNothing);

      // Clean grouped sections & human copy appear right at top.
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.text('Pure black OLED canvas'), findsOneWidget);
      expect(find.text('Security'), findsOneWidget);
      expect(find.text('Unlock with fingerprint or face'), findsOneWidget);
      expect(find.byType(FolioBubbleSwitch), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pumpAndSettle();
    });

    testWidgets('Home hero card, dots, and Mark Paid fit above the fold on 390x844',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.creditCards).insert(
            CreditCardsCompanion.insert(
              bankName: 'ICICI',
              cardName: 'Coral',
              last4: '4321',
              statementDay: 15,
              dueDay: 3,
              totalDue: const Value(14320.0),
              minDue: const Value(720.0),
              skinId: const Value('terracotta_glow'),
              sortOrder: const Value(0),
            ),
          );
      await db.into(db.creditCards).insert(
            CreditCardsCompanion.insert(
              bankName: 'HDFC',
              cardName: 'Millennia',
              last4: '8765',
              statementDay: 18,
              dueDay: 7,
              totalDue: const Value(9500.0),
              minDue: const Value(480.0),
              skinId: const Value('royal_sapphire'),
              sortOrder: const Value(1),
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
            theme: FolioTheme.dark(),
            home: const CardsHomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mark Paid'), findsOneWidget);
      final markPaidBottom = tester.getBottomLeft(find.text('Mark Paid')).dy;
      // Floating dock sits at bottom ~78dp (64 + 14); action module clears it cleanly.
      expect(markPaidBottom, lessThan(844 - 78));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pumpAndSettle();
      await db.close();
    });
  });
}
