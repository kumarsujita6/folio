import 'core/ui/privacy_curtain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/platform_channel_service.dart';
import 'data/repositories/folio_repository.dart';
import 'features/sms/domain/discovery.dart';

import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'core/services/notification_service.dart';
import 'core/services/settings_service.dart';
import 'data/db/app_database.dart';
import 'data/providers/folio_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Strip unused Lucide weight fonts down to a single glyph in release builds.
  LucideIcons.forceCompileTimeTreeShaking();

  // Lock portrait ergonomics for tactile card wallet experience.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize local notifications offline.
  final notifications = NotificationService();
  await notifications.initialize();

  // One-time cleanup of obsolete BYOK Gemini credentials/preferences on upgrade.
  await SettingsService().cleanupLegacyAiSecrets();

  try {
    final flags=SettingsService();
    reduceMotion4.value=await flags.readFlag4('motion');
    graphite4.value=await flags.readFlag4('graphite');
  } catch (_) {
    // Optional visual preferences must not block opening the vault.
  }

  // Open AES-256 SQLCipher encrypted local database using Keystore-managed key.
  final AppDatabase database;
  try {
    final dir = await getApplicationDocumentsDirectory();
    if (!await File('${dir.path}/folio_vault.db').exists()) {
      await SettingsService().writeBiometricEnabled(false);
    }
    database = await AppDatabase.openEncrypted();
    await database.customSelect('SELECT 1').get();
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Text(
                'Vault unavailable. No records were replaced. Unlock the device and reopen Folio. Keep the original app data and any encrypted backups.',
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const FolioApp(),
    ),
  );
}

@pragma('vm:entry-point')
Future<void> backgroundScan() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppDatabase? db;
  var ok = false;
  try {
    final prefs = SettingsService();
    Future<bool> allowed() async =>
        await PlatformChannelService.live() && await prefs.readSmsSyncEnabled();
    if (!await allowed()) return;
    db = await AppDatabase.openEncrypted();
    final alerts = NotificationService();
    final reminders = await prefs.readRemindersEnabled();
    if (reminders) await alerts.initialize();
    final service = Discovery(
      db,
      FolioRepository(db: db, notifications: alerts),
    );
    final stats = await service.scan(
      read: PlatformChannelService().readInboxSmsSince,
      allowed: allowed,
      since: DateTime.now()
          .subtract(const Duration(hours: 48))
          .millisecondsSinceEpoch,
      scope: 'live-overlap',
      repeatWindow: true,
      reminders: reminders,
      maxPages: 24,
      auto: await prefs.readSmsAutoApplyUpdates(),
    );
    ok = stats.complete;
    if (ok) {
      await prefs.writeLastSmsScanTimestamp(
        DateTime.now().millisecondsSinceEpoch,
      );
    }
  } catch (_) {
    ok = false;
  } finally {
    await db?.close();
    await PlatformChannelService.complete(ok);
  }
}
