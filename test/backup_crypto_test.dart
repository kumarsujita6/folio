import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/backup_crypto_service.dart';

void main() {
  group('BackupCryptoService', () {
    // Lower iterations strictly inside unit tests for snappy execution.
    final crypto = BackupCryptoService(iterations: 2000);

    final samplePayload = <String, dynamic>{
      'app': 'Folio',
      'schemaVersion': 1,
      'bankAccounts': [
        {
          'id': 1,
          'bankName': 'HDFC Bank',
          'accountNickname': 'Salary',
          'accountType': 'Salary',
          'last4': '4821',
          'currentBalance': 142500.0,
          'skinId': 'royal_sapphire',
        },
      ],
      'creditCards': [
        {
          'id': 10,
          'bankName': 'Axis',
          'cardName': 'Burgundy',
          'network': 'Mastercard',
          'last4': '7194',
          'totalDue': 26800.0,
          'isPaidThisCycle': false,
          'skinId': 'crimson_silk',
        },
      ],
    };

    test('encrypts and decrypts payload round-trip cleanly', () async {
      final envelope = await crypto.encryptPayload(
        payload: samplePayload,
        passphrase: 'strong-passphrase-123',
      );

      // Plaintext bank names must not leak into encrypted envelope.
      expect(envelope.contains('HDFC Bank'), isFalse);
      expect(envelope.contains('7194'), isFalse);

      final restored = await crypto.decryptPayload(
        encryptedEnvelope: envelope,
        passphrase: 'strong-passphrase-123',
      );

      expect(restored, equals(samplePayload));
    });

    test('produces different ciphertexts for the same input via random salt/nonce', () async {
      final e1 = await crypto.encryptPayload(
        payload: samplePayload,
        passphrase: 'same-passphrase',
      );
      final e2 = await crypto.encryptPayload(
        payload: samplePayload,
        passphrase: 'same-passphrase',
      );
      expect(e1, isNot(equals(e2)));
    });

    test('rejects wrong passphrase and tampered ciphertext', () async {
      final envelope = await crypto.encryptPayload(
        payload: samplePayload,
        passphrase: 'correct-passphrase',
      );

      await expectLater(
        () => crypto.decryptPayload(
          encryptedEnvelope: envelope,
          passphrase: 'wrong-passphrase',
        ),
        throwsA(isA<BackupCryptoException>()),
      );

      final map = Map<String, dynamic>.from(
        jsonDecode(envelope) as Map<String, dynamic>,
      );
      final rawBytes = base64Decode(map['ciphertext'] as String);
      rawBytes[0] = rawBytes[0] ^ 0xFF;
      map['ciphertext'] = base64Encode(rawBytes);

      await expectLater(
        () => crypto.decryptPayload(
          encryptedEnvelope: jsonEncode(map),
          passphrase: 'correct-passphrase',
        ),
        throwsA(isA<BackupCryptoException>()),
      );
    });

    test('rejects short passphrase and malformed backup files', () async {
      await expectLater(
        () => crypto.encryptPayload(payload: samplePayload, passphrase: '123'),
        throwsA(isA<BackupCryptoException>()),
      );
      await expectLater(
        () => crypto.decryptPayload(
          encryptedEnvelope: 'not json',
          passphrase: 'valid-passphrase',
        ),
        throwsA(isA<BackupCryptoException>()),
      );
    });
  });
}
