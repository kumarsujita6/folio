import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Offline AES-256-GCM + PBKDF2-HMAC-SHA256 encrypted backup envelope.
///
/// Format (JSON UTF-8):
/// ```json
/// {
///   "format": "folio_encrypted_backup",
///   "version": 1,
///   "kdf": "PBKDF2-HMAC-SHA256",
///   "iterations": 120000,
///   "cipher": "AES-256-GCM",
///   "salt": "<base64>",
///   "nonce": "<base64>",
///   "ciphertext": "<base64>",
///   "mac": "<base64>"
/// }
/// ```
class BackupCryptoService {
  BackupCryptoService({this._iterations = defaultIterations});

  static const String formatTag = 'folio_encrypted_backup';
  static const int schemaVersion = 1;
  static const int defaultIterations = 120000;

  final int _iterations;
  final AesGcm _cipher = AesGcm.with256bits();

  Future<SecretKey> _deriveKey({
    required String passphrase,
    required List<int> salt,
    required int iterations,
  }) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  List<int> _secureRandomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  /// Encrypts a JSON-serializable [payload] using [passphrase].
  Future<String> encryptPayload({
    required Map<String, dynamic> payload,
    required String passphrase,
  }) async {
    if (passphrase.length < 6) {
      throw const BackupCryptoException(
        'Passphrase must be at least 6 characters long.',
      );
    }
    final salt = _secureRandomBytes(16);
    final nonce = _secureRandomBytes(12);
    final key = await _deriveKey(
      passphrase: passphrase,
      salt: salt,
      iterations: _iterations,
    );
    final clearBytes = utf8.encode(jsonEncode(payload));
    final secretBox = await _cipher.encrypt(
      clearBytes,
      secretKey: key,
      nonce: nonce,
    );

    final envelope = <String, dynamic>{
      'format': formatTag,
      'version': schemaVersion,
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': _iterations,
      'cipher': 'AES-256-GCM',
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  /// Decrypts and authenticates an encrypted backup JSON envelope.
  /// Throws [BackupCryptoException] on wrong passphrase, tampering, or bad format.
  Future<Map<String, dynamic>> decryptPayload({
    required String encryptedEnvelope,
    required String passphrase,
  }) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoException('Enter your backup passphrase.');
    }
    if (encryptedEnvelope.length > 50 * 1024 * 1024) {
      throw const BackupCryptoException('Backup file exceeds maximum size.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(encryptedEnvelope);
    } on FormatException {
      throw const BackupCryptoException(
        'Selected file is not a valid Folio backup.',
      );
    }

    if (decoded is! Map<String, dynamic> || decoded['format'] != formatTag) {
      throw const BackupCryptoException(
        'Unrecognized backup file format.',
      );
    }

    final version = decoded['version'];
    if (version is! int || version > schemaVersion) {
      throw const BackupCryptoException(
        'This backup was created with a newer version of Folio.',
      );
    }

    try {
      final iterations = decoded['iterations'] as int;
      if (iterations < 1000 || iterations > 2000000) {
        throw const BackupCryptoException('Invalid backup key parameters.');
      }
      final salt = base64Decode(decoded['salt'] as String);
      final nonce = base64Decode(decoded['nonce'] as String);
      final cipherText = base64Decode(decoded['ciphertext'] as String);
      final macBytes = base64Decode(decoded['mac'] as String);

      final key = await _deriveKey(
        passphrase: passphrase,
        salt: salt,
        iterations: iterations,
      );
      final box = SecretBox(
        cipherText,
        nonce: nonce,
        mac: Mac(macBytes),
      );
      final clearBytes = await _cipher.decrypt(box, secretKey: key);
      final payload = jsonDecode(utf8.decode(clearBytes));
      if (payload is! Map<String, dynamic>) {
        throw const BackupCryptoException('Backup contents are malformed.');
      }
      return payload;
    } on SecretBoxAuthenticationError {
      throw const BackupCryptoException(
        'Wrong passphrase or backup file was tampered with.',
      );
    } on BackupCryptoException {
      rethrow;
    } catch (_) {
      throw const BackupCryptoException(
        'Could not decrypt backup file. Check the passphrase and try again.',
      );
    }
  }
}

class BackupCryptoException implements Exception {
  const BackupCryptoException(this.message);
  final String message;

  @override
  String toString() => message;
}
