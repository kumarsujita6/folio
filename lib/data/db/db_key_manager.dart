import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages the random 256-bit SQLCipher encryption key in Android Keystore
/// via [FlutterSecureStorage] (AES-256-GCM + RSA OAEP key wrapping).
class DbKeyManager {
  DbKeyManager({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(
              keyCipherAlgorithm:
                  KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
              storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
            ),
          );

  static const String _keyName = 'folio_sqlcipher_db_key_v1';
  static final RegExp _hex64 = RegExp(r'^[0-9a-fA-F]{64}$');

  final FlutterSecureStorage _storage;

  /// Reads the existing 256-bit hex key or generates and stores a new one.
  Future<String> getOrCreateHexKey({bool existingVault = false}) async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null && _hex64.hasMatch(existing)) {
      return existing.toLowerCase();
    }
    if (existing != null || existingVault) {
      throw StateError('Vault key unavailable. Existing data was preserved.');
    }
    final generated = generateRandomHexKey();
    await _storage.write(key: _keyName, value: generated);
    return generated;
  }

  /// Generates a cryptographically secure 256-bit (64 hex chars) key.
  static String generateRandomHexKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
