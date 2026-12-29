import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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

  group('Folio privacy & consolidated network guardrails', () {
    test('AndroidManifest keeps READ_MEDIA_IMAGES and QUERY_ALL_PACKAGES absent and allowBackup=false', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(
        RegExp(r'<uses-permission[^>]*READ_MEDIA_IMAGES').hasMatch(manifest),
        isFalse,
      );
      expect(
        RegExp(r'<uses-permission[^>]*QUERY_ALL_PACKAGES').hasMatch(manifest),
        isFalse,
      );
      expect(manifest.contains('android:allowBackup="false"'), isTrue);
      for (final required in [
        'android.permission.RECEIVE_SMS',
        'android.permission.BROADCAST_SMS',
        'android.permission.BIND_JOB_SERVICE',
        '.PrivateWidget',
        '.CatchUpService',
      ]) {
        expect(manifest, contains(required));
      }
      expect(manifest, isNot(contains('android.permission.SEND_SMS')));
      final kotlin = Directory('android/app/src/main/kotlin')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.kt'));
      for (final f in kotlin) {
        final code = f.readAsStringSync();
        expect(
          code,
          isNot(
            matches(
              RegExp(
                r'java\.net\.|openConnection\(|okhttp3|android\.webkit\.WebView|javax\.net\.ssl|Log\.[idewv]\(',
              ),
            ),
          ),
        );
        if (f.path.endsWith('Inbox.kt')) {
          expect(code, isNot(contains('intent.extras')));
        }
        if (f.path.endsWith('PrivateWidget.kt')) {
          expect(code, isNot(contains('setTextViewText')));
        }
      }
      expect(manifest.contains('android:scheme="upi"'), isTrue);
      expect(manifest.contains('android.hardware.nfc'), isTrue);
      expect(manifest.contains('android:name=".FolioFileProvider"'), isTrue);
      expect(
        manifest.contains(
          'android:authorities="\${applicationId}.folio_updater_provider"',
        ),
        isTrue,
      );
      final releaseManifest = File(
        'android/app/src/release/AndroidManifest.xml',
      ).readAsStringSync();
      expect(releaseManifest.contains('READ_MEDIA_IMAGES'), isTrue);
      expect(releaseManifest.contains('QUERY_ALL_PACKAGES'), isTrue);
    });

    test(
      'Gemini AI client, endpoints, and lib/features/ai are completely absent',
      () {
        expect(Directory('lib/features/ai').existsSync(), isFalse);
        expect(
          File('lib/core/network/ai_http_guard.dart').existsSync(),
          isFalse,
        );

        final forbidden = RegExp(
          r'(generativelanguage\.googleapis\.com|AiHttpGuard|ai_http_guard|FinancialAnonymizer|AiBrainstormScreen|generateContent|x-goog-api-key)',
        );
        final violations = <String>[];
        for (final entity in Directory('lib').listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.dart')) continue;
          final text = entity.readAsStringSync();
          if (forbidden.hasMatch(text)) {
            violations.add(entity.path.replaceAll('\\', '/'));
          }
        }
        expect(
          violations,
          isEmpty,
          reason: 'Unexpected Gemini/AI references remain in lib/: $violations',
        );
      },
    );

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

    test('Standard has no mail transport and rejects non-release URLs', () {
      final guard = File('lib/core/network/network_policy_guard.dart')
          .readAsStringSync();
      expect(guard, isNot(contains('SecureSocket')));
      for (final url in [
        'https://github.com/kumarsujita6/folio/issues',
        'https://github.com:993/kumarsujita6/folio/releases/download/v3.0.0/Folio-v3.0.0.apk',
        'https://user@github.com/kumarsujita6/folio/releases/download/v3.0.0/Folio-v3.0.0.apk',
        'https://github.com/kumarsujita6/folio/releases/download/v3.0.0/Folio-v3.0.0.apk?account=x',
        'https://objects.githubusercontent.com/unrelated',
      ]) {
        expect(
          () => NetworkPolicyGuard.validateGithubAssetEndpoint(Uri.parse(url)),
          throwsA(isA<NetworkPolicyException>()),
        );
      }
      expect(
        () => NetworkPolicyGuard.validateGithubReleaseApiEndpoint(
          Uri.parse(
            'https://api.github.com/repos/kumarsujita6/folio/releases/latest?device=test',
          ),
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
      final native = Directory('android/app/src/main/kotlin')
          .listSync(recursive: true)
          .whereType<File>()
          .map((e) => e.readAsStringSync())
          .join();
      expect(
        native,
        isNot(
          matches(
            RegExp(r'HttpURLConnection|OkHttp|java\.net\.|\.openConnection\('),
          ),
        ),
      );
      expect(native, contains('getPackageArchiveInfo'));
      expect(native, contains('MessageDigest'));
      expect(
        File('android/app/build.gradle.kts').readAsStringSync(),
        isNot(contains('getByName("debug")')),
      );
    });

    test('NfcCardResult never exposes full PAN or expiry fields', () {
      final code = File('lib/features/cards/nfc/emv_apdu_parser.dart')
          .readAsStringSync();
      expect(code.contains('fillRange(0, rawApduResponse.length, 0)'), isTrue);
      expect(code.contains('final String? fullPan'), isFalse);
      expect(code.contains('final String? expiryDate'), isFalse);
    });

    test('GitHub updater strictly allowlists kumarsujita6/folio & never runs on app startup', () {
      expect(
        () => NetworkPolicyGuard.validateGithubReleaseApiEndpoint(
          Uri.parse(
            'https://api.github.com/repos/kumarsujita6/folio/releases/latest',
          ),
        ),
        returnsNormally,
      );
      expect(
        () => NetworkPolicyGuard.validateGithubReleaseApiEndpoint(
          Uri.parse('https://api.github.com/repos/other/repo/releases/latest'),
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
      expect(
        () => NetworkPolicyGuard.validateGithubReleaseApiEndpoint(
          Uri.parse(
            'http://api.github.com/repos/kumarsujita6/folio/releases/latest',
          ),
        ),
        throwsA(isA<NetworkPolicyException>()),
      );

      expect(
        () => NetworkPolicyGuard.validateGithubAssetEndpoint(
          Uri.parse(
            'https://github.com/kumarsujita6/folio/releases/download/v0.4.2/Folio-v0.4.2.apk',
          ),
        ),
        returnsNormally,
      );
      expect(
        () => NetworkPolicyGuard.validateGithubAssetEndpoint(
          Uri.parse(
            'https://release-assets.githubusercontent.com/github-production-release-asset/12345678/11111111-1111-1111-1111-111111111111?sig=signed',
          ),
        ),
        returnsNormally,
      );
      expect(
        () => NetworkPolicyGuard.validateGithubAssetEndpoint(
          Uri.parse(
            'https://github.com/other/repo/releases/download/v1.0.0/evil.apk',
          ),
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
      expect(
        () => NetworkPolicyGuard.validateGithubAssetEndpoint(
          Uri.parse('https://evil.example.com/Folio-v0.4.2.apk'),
        ),
        throwsA(isA<NetworkPolicyException>()),
      );

      // Ensure app startup (lib/app.dart and lib/main.dart) never invokes checkForUpdates.
      final appDart = File('lib/app.dart').readAsStringSync();
      final mainDart = File('lib/main.dart').readAsStringSync();
      expect(appDart.contains('checkForUpdates'), isFalse);
      expect(mainDart.contains('checkForUpdates'), isFalse);

      // Ensure file_paths.xml exposes strictly cacheDir/updates/.
      final filePaths = File('android/app/src/main/res/xml/file_paths.xml')
          .readAsStringSync();
      expect(filePaths.contains('path="updates/"'), isTrue);
      expect(filePaths.contains('external-path'), isFalse);
      expect(filePaths.contains('root-path'), isFalse);
    });
  });
}
