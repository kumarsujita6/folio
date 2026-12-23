import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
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

  // Open AES-256 SQLCipher encrypted local database using Keystore-managed key.
  final database = await AppDatabase.openEncrypted();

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
