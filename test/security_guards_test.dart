import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/network/ai_http_guard.dart';
import 'package:folio/core/network/network_policy_guard.dart';
import 'package:folio/core/services/biometric_lock_service.dart';
import 'package:folio/core/utils/validators.dart';

void main() {
  group('FolioValidators.last4', () {
    test('accepts strictly 4 numeric digits', () {
      expect(FolioValidators.last4('4682'), isNull);
      expect(FolioValidators.last4('0007'), isNull);
    });

    test('rejects full card numbers, letters, and incomplete values', () {
      expect(FolioValidators.last4('4111111111111111'), isNotNull);
      expect(FolioValidators.last4('12345'), isNotNull);
      expect(FolioValidators.last4('123'), isNotNull);
      expect(FolioValidators.last4('12ab'), isNotNull);
      expect(FolioValidators.last4(''), isNotNull);
    });
  });

  group('BiometricLockService.shouldRelock', () {
    final bg = DateTime(2026, 12, 21, 14, 0, 0);

    test('re-locks after 30 seconds in background when enabled', () {
      expect(
        BiometricLockService.shouldRelock(
          backgroundedAt: bg,
          resumedAt: bg.add(const Duration(seconds: 29)),
          lockEnabled: true,
        ),
        isFalse,
      );
      expect(
        BiometricLockService.shouldRelock(
          backgroundedAt: bg,
          resumedAt: bg.add(const Duration(seconds: 30)),
          lockEnabled: true,
        ),
        isTrue,
      );
      expect(
        BiometricLockService.shouldRelock(
          backgroundedAt: bg,
          resumedAt: bg.add(const Duration(minutes: 5)),
          lockEnabled: false,
        ),
        isFalse,
      );
    });
  });

  group('Phase 4 privacy & consolidated network guardrails', () {
    test('AndroidManifest keeps READ_MEDIA_IMAGES and QUERY_ALL_PACKAGES absent and allowBackup=false', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(
        RegExp(r'<uses-permission[^>]*READ_MEDIA_IMAGES').hasMatch(manifest),
        isFalse,
      );
      expect(
        RegExp(r'<uses-permission[^>]*QUERY_ALL_PACKAGES').hasMatch(manifest),
        isFalse,
      );
      expect(manifest.contains('android:allowBackup="false"'), isTrue);
      expect(manifest.contains('android:scheme="upi"'), isTrue);
      expect(manifest.contains('android.hardware.nfc'), isTrue);
    });

    test('only network_policy_guard.dart may open HTTP or socket connections across lib/', () {
      final violations = <String>[];
      final forbidden = RegExp(
        r'''(package:http/|package:dio/|\bHttpClient\s*\(|\bWebSocket\.|\bSocket\.connect|\bSecureSocket\.connect)''',
      );

      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final normalized = entity.path.replaceAll('\\', '/');
        if (normalized.endsWith('lib/core/network/network_policy_guard.dart')) {
          continue;
        }
        final text = entity.readAsStringSync();
        if (forbidden.hasMatch(text)) {
          violations.add(normalized);
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Unexpected network calls outside network_policy_guard.dart: $violations',
      );
    });

    test('NetworkPolicyGuard & AiHttpGuard strictly allowlist Gemini HTTPS and IMAP TLS 993', () {
      expect(AiHttpGuard.allowedHost, 'generativelanguage.googleapis.com');
      expect(
        () => AiHttpGuard.validateEndpoint(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
          ),
        ),
        returnsNormally,
      );
      expect(
        () => AiHttpGuard.validateEndpoint(
          Uri.parse(
            'http://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
          ),
        ),
        throwsA(isA<AiGuardException>()),
      );
      expect(
        () => AiHttpGuard.validateEndpoint(
          Uri.parse(
            'https://evil.example.com/v1beta/models/gemini:generateContent',
          ),
        ),
        throwsA(isA<AiGuardException>()),
      );

      // IMAP rules
      expect(
        NetworkPolicyGuard.validateImapTarget(
          imapEnabled: true,
          configuredHost: 'imap.gmail.com',
          targetHost: 'imap.gmail.com',
          port: 993,
        ),
        'imap.gmail.com',
      );
      expect(
        () => NetworkPolicyGuard.validateImapTarget(
          imapEnabled: false,
          configuredHost: 'imap.gmail.com',
          targetHost: 'imap.gmail.com',
          port: 993,
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
      expect(
        () => NetworkPolicyGuard.validateImapTarget(
          imapEnabled: true,
          configuredHost: 'imap.gmail.com',
          targetHost: 'imap.gmail.com',
          port: 143,
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
      expect(
        () => NetworkPolicyGuard.validateImapTarget(
          imapEnabled: true,
          configuredHost: 'imap.gmail.com',
          targetHost: 'evil.example.com',
          port: 993,
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
    });

    test('NfcCardResult never exposes full PAN or expiry fields', () {
      final code = File('lib/features/cards/nfc/emv_apdu_parser.dart')
          .readAsStringSync();
      expect(code.contains('fillRange(0, rawApduResponse.length, 0)'), isTrue);
      expect(code.contains('final String? fullPan'), isFalse);
      expect(code.contains('final String? expiryDate'), isFalse);
    });
  });
}
