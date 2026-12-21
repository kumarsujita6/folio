import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Persists Folio's local preferences, BYOK Gemini API key, and optional IMAP
/// credentials inside Android Keystore-backed encrypted storage
/// (`flutter_secure_storage`).
class SettingsService {
  SettingsService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                keyCipherAlgorithm:
                    KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
                storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
              ),
            );

  static const _kThemeMode = 'folio_theme_mode';
  static const _kBiometricEnabled = 'folio_biometric_enabled';
  static const _kRemindersEnabled = 'folio_reminders_enabled';
  static const _kAiEnabled = 'folio_ai_enabled';
  static const _kGeminiApiKey = 'folio_byok_gemini_api_key';
  static const _kGeminiModel = 'folio_byok_gemini_model';
  static const _kPersistAiChat = 'folio_persist_ai_chat';
  static const _kSmsSyncEnabled = 'folio_sms_sync_enabled';

  // Phase 4: Optional IMAP Email Sync (OFF by default)
  static const _kImapEnabled = 'folio_imap_enabled';
  static const _kImapHost = 'folio_imap_host';
  static const _kImapEmail = 'folio_imap_email';
  static const _kImapAppPassword = 'folio_imap_app_password';
  static const _kImapLastUid = 'folio_imap_last_uid';
  static const _kImapLastSyncAt = 'folio_imap_last_sync_at';

  static const String defaultGeminiModel = 'gemini-2.5-flash';
  static const String defaultImapHost = 'imap.gmail.com';

  final FlutterSecureStorage _storage;

  Future<ThemeMode> readThemeMode() async {
    final value = await _storage.read(key: _kThemeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      _ => ThemeMode.dark,
    };
  }

  Future<void> writeThemeMode(ThemeMode mode) async {
    await _storage.write(
      key: _kThemeMode,
      value: mode == ThemeMode.light ? 'light' : 'dark',
    );
  }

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

  // --- Phase 3: BYOK Gemini AI (OFF by default) ---

  Future<bool> readAiEnabled() async {
    final value = await _storage.read(key: _kAiEnabled);
    return value == 'true';
  }

  Future<void> writeAiEnabled(bool enabled) async {
    await _storage.write(key: _kAiEnabled, value: enabled.toString());
  }

  Future<String?> readGeminiApiKey() async {
    final value = await _storage.read(key: _kGeminiApiKey);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  Future<void> writeGeminiApiKey(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _kGeminiApiKey);
    } else {
      await _storage.write(key: _kGeminiApiKey, value: trimmed);
    }
  }

  Future<void> deleteGeminiApiKey() async {
    await _storage.delete(key: _kGeminiApiKey);
  }

  Future<String> readGeminiModel() async {
    final value = await _storage.read(key: _kGeminiModel);
    if (value == null || value.trim().isEmpty) return defaultGeminiModel;
    return value.trim();
  }

  Future<void> writeGeminiModel(String model) async {
    final trimmed = model.trim();
    await _storage.write(
      key: _kGeminiModel,
      value: trimmed.isEmpty ? defaultGeminiModel : trimmed,
    );
  }

  Future<bool> readPersistAiChat() async {
    final value = await _storage.read(key: _kPersistAiChat);
    return value == 'true';
  }

  Future<void> writePersistAiChat(bool persist) async {
    await _storage.write(key: _kPersistAiChat, value: persist.toString());
  }

  // --- Phase 3: Optional On-Device SMS Sync (OFF by default) ---

  Future<bool> readSmsSyncEnabled() async {
    final value = await _storage.read(key: _kSmsSyncEnabled);
    return value == 'true';
  }

  Future<void> writeSmsSyncEnabled(bool enabled) async {
    await _storage.write(key: _kSmsSyncEnabled, value: enabled.toString());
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

  Future<int> readImapLastUid() async {
    final value = await _storage.read(key: _kImapLastUid);
    return int.tryParse(value ?? '') ?? 0;
  }

  Future<void> writeImapLastUid(int uid) async {
    await _storage.write(key: _kImapLastUid, value: uid.toString());
  }

  Future<DateTime?> readImapLastSyncAt() async {
    final value = await _storage.read(key: _kImapLastSyncAt);
    return value != null ? DateTime.tryParse(value) : null;
  }

  Future<void> writeImapLastSyncAt(DateTime dt) async {
    await _storage.write(key: _kImapLastSyncAt, value: dt.toIso8601String());
  }
}
