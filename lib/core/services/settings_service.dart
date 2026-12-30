import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

enum UpdateEvent {
  current('Up to date'),
  available('Update available'),
  failed('Check failed'),
  verified('Download verified'),
  rejected('Download failed'),
  cancelled('Download cancelled');

  const UpdateEvent(this.label);
  final String label;
}

/// Persists Folio's local preferences and optional IMAP credentials inside
/// Android Keystore-backed encrypted storage (`flutter_secure_storage`).
class SettingsService {
  SettingsService({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(
              keyCipherAlgorithm:
                  KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
              storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
            ),
          );

  static const _updates = 'manual_update_events';

  Future<List<String>> updateEvents() async {
    final items = (await _storage.read(key: _updates))?.split('\n') ?? [];
    return items.where((s) => s.isNotEmpty).take(10).toList();
  }

  Future<void> recordUpdate(UpdateEvent event) async {
    // Store no URLs, response bodies, device properties or exception text.
    try {
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 16)
          .replaceFirst('T', ' ');
      final entries = ['$stamp \u00B7 ${event.label}', ...await updateEvents()];
      await _storage.write(key: _updates, value: entries.take(10).join('\n'));
    } catch (_) {
      // History is optional. A failed history write must never trigger a retry.
    }
  }

  Future<void> clearUpdateEvents() => _storage.delete(key: _updates);

  static const _kThemeMode = 'folio_theme_mode';
  static const _kBiometricEnabled = 'folio_biometric_enabled';
  static const _kRemindersEnabled = 'folio_reminders_enabled';
  static const _kSmsSyncEnabled = 'folio_sms_sync_enabled';
  static const _kSmsAutoScanOnOpen = 'folio_sms_auto_scan_on_open';
  static const _kSmsAutoApplyUpdates = 'folio_sms_auto_apply_updates';
  static const _kLastSmsScanTimestamp = 'folio_last_sms_scan_timestamp_ms';
  static const _kLegacyAiCleaned = 'folio_legacy_ai_cleaned_v1';

  /// Obsolete preference and credential keys from pre-v0.5.1 builds, deleted
  /// once on startup so no leftover credentials remain in Android Keystore.
  static const List<String> legacyAiKeys = [
    'folio_ai_enabled',
    'folio_byok_gemini_api_key',
    'folio_byok_gemini_model',
    'folio_persist_ai_chat',
  ];

  // Phase 4: Optional IMAP Email Sync (OFF by default)
  static const _kImapEnabled = 'folio_imap_enabled';
  static const _kImapHost = 'folio_imap_host';
  static const _kImapEmail = 'folio_imap_email';
  static const _kImapAppPassword = 'folio_imap_app_password';
  static const _kImapLastUid = 'folio_imap_last_uid';
  static const _kImapLastSyncAt = 'folio_imap_last_sync_at';

  static const String defaultImapHost = 'imap.gmail.com';

  final FlutterSecureStorage _storage;

  /// One-time best-effort cleanup removing obsolete BYOK AI keys from Keystore.
  Future<void> cleanupLegacyAiSecrets() async {
    try {
      final done = await _storage.read(key: _kLegacyAiCleaned);
      if (done == 'true') return;
      for (final key in legacyAiKeys) {
        await _storage.delete(key: key);
      }
      await _storage.write(key: _kLegacyAiCleaned, value: 'true');
    } catch (_) {
      // Never block vault launch if Keystore cleanup fails.
    }
  }

  Future<bool> readFlag4(String name) async => await _storage.read(key:'folio4_$name')=='true';
  Future<void> saveFlag4(String name,bool enabled) =>
      _storage.write(key:'folio4_$name',value:enabled.toString());
  Future<String?> lastBackup4()=>_storage.read(key:'folio4_backup');
  Future<void> rememberBackup4()=>_storage.write(key:'folio4_backup',value:DateTime.now().toIso8601String());

  Future<ThemeMode> readThemeMode() async {
    final value = await _storage.read(key: _kThemeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  Future<void> writeThemeMode(ThemeMode mode) async {
    await _storage.write(
      key: _kThemeMode,
      value: switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.system => 'system',
        ThemeMode.dark => 'dark',
      },
    );
  }

  Future<bool> immediate() async =>
      await _storage.read(key: 'folio_immediate') == 'true';
  Future<void> saveImmediate(bool value) =>
      _storage.write(key: 'folio_immediate', value: value.toString());
  Future<List<int>> reminderDays() async {
    final raw = await _storage.read(key: 'reminder_days');
    return raw == null ? [5, 2, 0] : raw.split(',').map(int.parse).toList();
  }

  Future<void> saveDays(List<int> days) =>
      _storage.write(key: 'reminder_days', value: days.join(','));
  Future<bool> readBiometricEnabled() async {
    final value = await _storage.read(key: _kBiometricEnabled);
    return value == null ? true : value == 'true';
  }

  Future<void> writeBiometricEnabled(bool enabled) async {
    await _storage.write(key: _kBiometricEnabled, value: enabled.toString());
  }

  Future<bool> readRemindersEnabled() async {
    final value = await _storage.read(key: _kRemindersEnabled);
    return value == null ? true : value == 'true';
  }

  Future<void> writeRemindersEnabled(bool enabled) async {
    await _storage.write(key: _kRemindersEnabled, value: enabled.toString());
  }

  // --- Phase 3: Optional On-Device SMS Sync (OFF by default) ---

  Future<bool> readSmsSyncEnabled() async {
    final value = await _storage.read(key: _kSmsSyncEnabled);
    return value == 'true';
  }

  Future<void> writeSmsSyncEnabled(bool enabled) async {
    await _storage.write(key: _kSmsSyncEnabled, value: enabled.toString());
  }

  Future<bool> readSmsAutoScanOnOpen() async {
    final value = await _storage.read(key: _kSmsAutoScanOnOpen);
    return value == 'true';
  }

  Future<void> writeSmsAutoScanOnOpen(bool enabled) async {
    await _storage.write(key: _kSmsAutoScanOnOpen, value: enabled.toString());
  }

  Future<bool> readSmsAutoApplyUpdates() async {
    final value = await _storage.read(key: _kSmsAutoApplyUpdates);
    return value == 'true';
  }

  Future<void> writeSmsAutoApplyUpdates(bool enabled) async {
    await _storage.write(key: _kSmsAutoApplyUpdates, value: enabled.toString());
  }

  Future<int> readLastSmsScanTimestamp() async {
    final value = await _storage.read(key: _kLastSmsScanTimestamp);
    return int.tryParse(value ?? '') ?? 0;
  }

  /// Persists the last SMS scan timestamp monotonically so relaunches never
  /// reset the scan window backward.
  Future<void> writeLastSmsScanTimestamp(int timestampMs) async {
    if (timestampMs <= 0) return;
    final current = await readLastSmsScanTimestamp();
    if (timestampMs > current) {
      await _storage.write(
        key: _kLastSmsScanTimestamp,
        value: timestampMs.toString(),
      );
    }
  }

  // --- Phase 4: Optional IMAP Email Statement Sync (OFF by default) ---

  Future<bool> readImapEnabled() async {
    final value = await _storage.read(key: _kImapEnabled);
    return value == 'true';
  }

  Future<void> writeImapEnabled(bool enabled) async {
    await _storage.write(key: _kImapEnabled, value: enabled.toString());
  }

  Future<String> readImapHost() async {
    final value = await _storage.read(key: _kImapHost);
    if (value == null || value.trim().isEmpty) return defaultImapHost;
    return value.trim();
  }

  Future<void> writeImapHost(String host) async {
    final trimmed = host.trim();
    await _storage.write(
      key: _kImapHost,
      value: trimmed.isEmpty ? defaultImapHost : trimmed,
    );
  }

  Future<String?> readImapEmail() async {
    final value = await _storage.read(key: _kImapEmail);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  Future<void> writeImapEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _kImapEmail);
    } else {
      await _storage.write(key: _kImapEmail, value: trimmed);
    }
  }

  Future<String?> readImapAppPassword() async {
    final value = await _storage.read(key: _kImapAppPassword);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  Future<void> writeImapAppPassword(String password) async {
    final trimmed = password.replaceAll(' ', '').trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _kImapAppPassword);
    } else {
      await _storage.write(key: _kImapAppPassword, value: trimmed);
    }
  }

  Future<void> deleteImapCredentials() async {
    await _storage.delete(key: _kImapEmail);
    await _storage.delete(key: _kImapAppPassword);
    await _storage.delete(key: _kImapLastUid);
    await _storage.delete(key: _kImapLastSyncAt);
  }

  // Keep the cursor and its scope in one atomic value. A legacy bare UID
  // or a different account/UIDVALIDITY starts a fresh bounded sync.
  Future<int> readImapLastUid(String scopeHash) async {
    final value = await _storage.read(key: _kImapLastUid);
    final prefix = '$scopeHash:';
    if (value == null || !value.startsWith(prefix)) return 0;
    return int.tryParse(value.substring(prefix.length)) ?? 0;
  }

  Future<void> writeImapLastUid(String scopeHash, int uid) async {
    await _storage.write(key: _kImapLastUid, value: '$scopeHash:$uid');
  }

  Future<DateTime?> readImapLastSyncAt() async {
    final value = await _storage.read(key: _kImapLastSyncAt);
    return value != null ? DateTime.tryParse(value) : null;
  }

  Future<void> writeImapLastSyncAt(DateTime dt) async {
    await _storage.write(key: _kImapLastSyncAt, value: dt.toIso8601String());
  }
}
