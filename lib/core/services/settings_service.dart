import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists Folio's local preferences and BYOK Gemini API key inside Android
/// Keystore-backed encrypted storage (`flutter_secure_storage`).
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

  static const String defaultGeminiModel = 'gemini-2.5-flash';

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
}
