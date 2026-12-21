import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists Folio's local preferences inside encrypted key-value storage.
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

  final FlutterSecureStorage _storage;

  Future<ThemeMode> readThemeMode() async {
    final value = await _storage.read(key: _kThemeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      _ => ThemeMode.dark, // Default: Pitch-Black AMOLED Dark Mode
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
    // Enabled by default for security-first vault protection.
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
}
