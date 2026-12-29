import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/app.dart';
import 'package:folio/core/services/biometric_lock_service.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/core/ui/privacy_curtain.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/lock/screens/lock_screen.dart';
import 'package:folio/features/shell/home_shell.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements LocalAuthentication {}

class _Preferences extends Mock implements SettingsService {}

class _Device extends Mock implements PlatformChannelService {}

class _Gate extends Mock implements BiometricLockService {}

class _Settings extends AppSettingsNotifier {
  @override
  AppSettingsState build() =>
      const AppSettingsState(biometricEnabled: true, remindersEnabled: false);
}

void main() {
  testWidgets(
    '16 update history retains only ten generic local results and can be cleared',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final history = SettingsService();
      for (int i = 0; i < 10; i++) {
        await history.recordUpdate(UpdateEvent.current);
      }
      await history.recordUpdate(UpdateEvent.verified);
      final items = await history.updateEvents();
      expect(items, hasLength(10));
      expect(items.first, endsWith('Download verified'));
      expect(items.last, endsWith('Up to date'));
      await history.clearUpdateEvents();
      expect(await history.updateEvents(), isEmpty);
    },
  );
  testWidgets('12 device capability failure never authenticates', (
    tester,
  ) async {
    final os = _Auth();
    final gate = BiometricLockService(auth: os);
    when(os.isDeviceSupported)
        .thenThrow(PlatformException(code: 'unavailable'));
    expect(await gate.authenticate(), AuthAttemptStatus.failed);
    when(os.isDeviceSupported).thenAnswer((_) async => false);
    expect(await gate.authenticate(), AuthAttemptStatus.deviceUnsupported);
  });

  testWidgets(
    '12 and 16 protected cold start, retry, pending intent, privacy and immediate relock without HTTP',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final attempts = <AuthAttemptStatus>[
        AuthAttemptStatus.deviceUnsupported,
        AuthAttemptStatus.missingCredentials,
        AuthAttemptStatus.failed,
        AuthAttemptStatus.cancelled,
        AuthAttemptStatus.lockedOut,
        AuthAttemptStatus.authenticated,
        AuthAttemptStatus.failed,
      ];
      final prefs = _Preferences(), device = _Device(), gate = _Gate();
      final notifications = NotificationService();
      when(prefs.readBiometricEnabled)
          .thenThrow(StateError('storage unavailable'));
      when(prefs.readSmsSyncEnabled).thenAnswer((_) async => false);
      when(prefs.readSmsAutoScanOnOpen).thenAnswer((_) async => false);
      when(device.consumePendingPdf).thenAnswer((_) async => null);
      when(() => gate.authenticate())
          .thenAnswer((_) async => attempts.removeAt(0));
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final scope = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appSettingsProvider.overrideWith(_Settings.new),
          platformChannelProvider.overrideWithValue(device),
          biometricLockServiceProvider.overrideWithValue(gate),
          settingsServiceProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(notifications),
        ],
      );
      addTearDown(() {
        immediateLock.value = false;
        hiddenVault.value = false;
      });
      int opened = 0;
      await HttpOverrides.runZoned(
        () async {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: scope,
              child: const FolioApp(),
            ),
          );
          notifications.target.value = 'card:1';
          await tester.pumpAndSettle();
          for (int i = 0; i < 5; i++) {
            expect(find.byType(LockScreen), findsOneWidget);
            expect(find.byType(HomeShell, skipOffstage: false), findsNothing);
            verifyNever(device.consumePendingPdf);
            expect(notifications.target.value, 'card:1');
            if (i == 4) notifications.target.value = null;
            await tester.tap(find.text('Unlock Folio'));
            await tester.pumpAndSettle();
          }
          expect(find.byType(HomeShell), findsOneWidget);
          verify(device.consumePendingPdf).called(1);
          for (final tab in ['Wallet', 'Money', 'Insights', 'Overview']) {
            await tester.tap(find.text(tab).last);
            await tester.pumpAndSettle();
          }
          hiddenVault.value = true;
          await tester.pumpAndSettle();
          expect(find.byType(HomeShell), findsNothing);
          expect(find.bySemanticsLabel('Overview'), findsNothing);
          await tester.tap(find.text('Show financial details'));
          await tester.pumpAndSettle();
          expect(find.byType(HomeShell), findsOneWidget);
          immediateLock.value = true;
          // Drive the app observer while the test engine can still draw a
          // frame. Pausing the binding itself disables frame production.
          (tester.state(find.byType(FolioApp)) as WidgetsBindingObserver)
              .didChangeAppLifecycleState(AppLifecycleState.paused);
          await tester.pump();
          expect(find.byType(HomeShell), findsNothing);
          (tester.state(find.byType(FolioApp)) as WidgetsBindingObserver)
              .didChangeAppLifecycleState(AppLifecycleState.resumed);
          await tester.pumpAndSettle();
          expect(attempts, isEmpty);
          expect(find.byType(HomeShell), findsNothing);
          expect(find.byType(LockScreen), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        },
        createHttpClient: (context) {
          opened++;
          throw StateError('Unexpected HTTP client');
        },
      );
      expect(opened, 0);
      scope.dispose();
      await tester.pump(const Duration(milliseconds: 100));
      final closing = db.close();
      await tester.pump(const Duration(milliseconds: 100));
      await closing;
    },
  );
}
