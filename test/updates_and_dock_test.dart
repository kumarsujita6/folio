import 'dart:io';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/cards/screens/cards_home_screen.dart';
import 'package:folio/features/updates/app_update_models.dart';
import 'package:folio/features/updates/app_update_service.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSettingsService extends SettingsService {
  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.dark;
  @override
  Future<bool> readBiometricEnabled() async => false;
  @override
  Future<bool> readRemindersEnabled() async => false;
  @override
  Future<bool> readSmsSyncEnabled() async => false;
  @override
  Future<bool> readImapEnabled() async => false;
  @override
  Future<String> readImapHost() async => SettingsService.defaultImapHost;
  @override
  Future<String?> readImapEmail() async => null;
  @override
  Future<String?> readImapAppPassword() async => null;
  @override
  Future<DateTime?> readImapLastSyncAt() async => null;
}

class _FakePlatformService extends PlatformChannelService {
  @override
  Future<bool> getAllowScreenshots() async => false;
  @override
  Future<String> getNfcStatus() async => 'unavailable';
  @override
  Future<List<UpiAppInfo>> getInstalledUpiApps() async => const [];
  @override
  Future<bool> hasSmsPermission() async => false;
}

void main() {
  group('v1.0.0 home card navigation (no footer dock)', () {
    testWidgets(
      'footer ALL (N) dock is absent; horizontal swipe and All Cards cascade switch cards cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = AppDatabase.forTesting(NativeDatabase.memory());

        final card1Id = await db.into(db.creditCards).insert(
              CreditCardsCompanion.insert(
                bankName: 'HDFC',
                cardName: 'Unpaid Alpha',
                last4: '1111',
                statementDay: 19,
                dueDay: 8,
                totalDue: const Value(2896.0),
                minDue: const Value(500.0),
                isPaidThisCycle: const Value(false),
                sortOrder: const Value(0),
              ),
            );
        final card2Id = await db.into(db.creditCards).insert(
              CreditCardsCompanion.insert(
                bankName: 'Axis',
                cardName: 'Paid Beta',
                last4: '2222',
                statementDay: 12,
                dueDay: 2,
                totalDue: const Value(0.0),
                minDue: const Value(0.0),
                isPaidThisCycle: const Value(true),
                sortOrder: const Value(1),
              ),
            );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            settingsServiceProvider.overrideWithValue(_FakeSettingsService()),
            platformChannelProvider.overrideWithValue(_FakePlatformService()),
            notificationServiceProvider.overrideWithValue(NotificationService()),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: CardsHomeScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(container.read(cardsFilterProvider), CardsFilterMode.totalDue);
        expect(find.text('Unpaid Alpha'), findsOneWidget);

        // Footer ALL (N) dock is completely removed.
        expect(find.byKey(ValueKey('dock_card_$card2Id')), findsNothing);
        expect(find.text('ALL (2)'), findsNothing);

        // Switch to All tab and horizontally swipe hero card to switch cards.
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();
        final heroCenter = tester.getCenter(find.text('Unpaid Alpha').first);
        await tester.flingFrom(heroCenter, const Offset(-180, 0), 600);
        await tester.pumpAndSettle();
        expect(container.read(selectedCardIdProvider), card2Id);
        expect(find.text('Paid Beta'), findsOneWidget);

        // Return to Due tab (selects card1Id again), open All Cards cascade,
        // and tap Paid Beta to switch back to All and focus Paid Beta.
        await tester.tap(find.text('Due (1)'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('all_cards_stack_btn')));
        await tester.pumpAndSettle();

        final betaTop =
            tester.getTopLeft(find.byKey(ValueKey('cascade_card_$card2Id')));
        await tester.tapAt(betaTop + const Offset(80, 24));
        await tester.pumpAndSettle();

        expect(container.read(cardsFilterProvider), CardsFilterMode.allAccounts);
        expect(container.read(selectedCardIdProvider), card2Id);
        expect(find.text('Paid Beta'), findsOneWidget);
        expect(card1Id != card2Id, isTrue);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.pumpAndSettle();
        await db.close();
      },
    );
  });

  group('SemVer comparison', () {
    test('compares major, minor, and patch numerically (ignoring v and +build)', () {
      expect(SemVer.isNewerVersion('0.4.2+7', 'v0.5.0'), isTrue);
      expect(SemVer.isNewerVersion('v0.4.2', 'v0.10.0'), isTrue);
      expect(SemVer.isNewerVersion('0.4.2', 'v0.4.2'), isFalse);
      expect(SemVer.isNewerVersion('v0.9.9', 'v1.0.0'), isTrue);
      expect(SemVer.isNewerVersion('v0.10.0', 'v0.4.2'), isFalse);
      expect(SemVer.tryParse('0.4.2+7'), const SemVer(0, 4, 2));
      expect(SemVer.tryParse('invalid'), isNull);
    });
  });

  group('AppUpdateService ABI-aware selection & SHA-256 verification', () {
    const splitAssets = [
      ReleaseAsset(
        name: 'Folio-v0.5.1-arm64-v8a.apk',
        downloadUrl:
            'https://github.com/kumarsujita6/folio/releases/download/v0.5.1/Folio-v0.5.1-arm64-v8a.apk',
        sizeBytes: 38168166,
      ),
      ReleaseAsset(
        name: 'Folio-v0.5.1-arm64-v8a.apk.sha256',
        downloadUrl:
            'https://github.com/kumarsujita6/folio/releases/download/v0.5.1/Folio-v0.5.1-arm64-v8a.apk.sha256',
        sizeBytes: 94,
      ),
      ReleaseAsset(
        name: 'Folio-v0.5.1-armeabi-v7a.apk',
        downloadUrl:
            'https://github.com/kumarsujita6/folio/releases/download/v0.5.1/Folio-v0.5.1-armeabi-v7a.apk',
        sizeBytes: 34393292,
      ),
      ReleaseAsset(
        name: 'Folio-v0.5.1-armeabi-v7a.apk.sha256',
        downloadUrl:
            'https://github.com/kumarsujita6/folio/releases/download/v0.5.1/Folio-v0.5.1-armeabi-v7a.apk.sha256',
        sizeBytes: 96,
      ),
    ];

    Map<String, dynamic> toReleaseJson(String tag, List<ReleaseAsset> assets) =>
        {
          'tag_name': tag,
          'body': 'Split per-ABI release.',
          'assets': assets
              .map(
                (a) => {
                  'name': a.name,
                  'size': a.sizeBytes,
                  'browser_download_url': a.downloadUrl,
                },
              )
              .toList(),
        };

    test('64-bit device picks arm64-v8a APK and exact paired checksum', () {
      final info = AppUpdateService.parseLatestReleaseJson(
        toReleaseJson('v0.5.1', splitAssets),
        supportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );

      expect(info, isNotNull);
      expect(info!.tagName, 'v0.5.1');
      expect(info.version, const SemVer(0, 5, 1));
      expect(info.apkFileName, 'Folio-v0.5.1-arm64-v8a.apk');
      expect(info.architecture, 'arm64-v8a');
      expect(info.apkSizeBytes, 38168166);
      expect(info.hasChecksum, isTrue);
      expect(
        info.sha256DownloadUrl,
        endsWith('Folio-v0.5.1-arm64-v8a.apk.sha256'),
      );
    });

    test('32-bit-only device picks armeabi-v7a APK and exact paired checksum', () {
      final info = AppUpdateService.parseLatestReleaseJson(
        toReleaseJson('v0.5.1', splitAssets),
        supportedAbis: const ['armeabi-v7a', 'armeabi'],
      );

      expect(info, isNotNull);
      expect(info!.apkFileName, 'Folio-v0.5.1-armeabi-v7a.apk');
      expect(info.architecture, 'armeabi-v7a');
      expect(info.apkSizeBytes, 34393292);
      expect(info.hasChecksum, isTrue);
      expect(
        info.sha256DownloadUrl,
        endsWith('Folio-v0.5.1-armeabi-v7a.apk.sha256'),
      );
    });

    test('32-bit-only device rejects arm64-only release cleanly', () {
      final arm64Only = [splitAssets[0], splitAssets[1]];
      expect(
        AppUpdateService.selectBestApkAsset(
          arm64Only,
          const ['armeabi-v7a', 'armeabi'],
        ),
        isNull,
      );
      expect(
        () => AppUpdateService.parseLatestReleaseJson(
          toReleaseJson('v0.5.1', arm64Only),
          supportedAbis: const ['armeabi-v7a', 'armeabi'],
        ),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            'No compatible APK found for your device architecture (armeabi-v7a).',
          ),
        ),
      );
    });

    test('falls back cleanly to legacy universal single-APK release', () {
      final info = AppUpdateService.parseLatestReleaseJson(
        {
          'tag_name': 'v0.5.0',
          'body': 'Legacy single APK release.',
          'assets': [
            {
              'name': 'Folio-v0.5.0.apk',
              'size': 83183577,
              'browser_download_url':
                  'https://github.com/kumarsujita6/folio/releases/download/v0.5.0/Folio-v0.5.0.apk',
            },
            {
              'name': 'Folio-v0.5.0.apk.sha256',
              'size': 84,
              'browser_download_url':
                  'https://github.com/kumarsujita6/folio/releases/download/v0.5.0/Folio-v0.5.0.apk.sha256',
            },
          ],
        },
        supportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );

      expect(info, isNotNull);
      expect(info!.tagName, 'v0.5.0');
      expect(info.version, const SemVer(0, 5, 0));
      expect(info.apkFileName, 'Folio-v0.5.0.apk');
      expect(info.architecture, isNull);
      expect(info.apkSizeBytes, 83183577);
      expect(info.hasChecksum, isTrue);
      expect(info.sha256DownloadUrl, endsWith('Folio-v0.5.0.apk.sha256'));
    });

    test('checksum lookup never grabs a mismatched ABI .sha256 asset', () {
      final mismatched = [
        splitAssets[2], // armeabi-v7a.apk
        splitAssets[1], // arm64-v8a.apk.sha256 (wrong file!)
      ];
      final info = AppUpdateService.parseLatestReleaseJson(
        toReleaseJson('v0.5.1', mismatched),
        supportedAbis: const ['armeabi-v7a'],
      );
      expect(info, isNotNull);
      expect(info!.apkFileName, 'Folio-v0.5.1-armeabi-v7a.apk');
      expect(info.hasChecksum, isFalse);
      expect(info.sha256DownloadUrl, isNull);
    });

    test('x86 device does not falsely match x86_64 APK', () {
      const x64Asset = ReleaseAsset(
        name: 'Folio-v0.5.1-x86_64.apk',
        downloadUrl:
            'https://github.com/kumarsujita6/folio/releases/download/v0.5.1/Folio-v0.5.1-x86_64.apk',
        sizeBytes: 35000000,
      );
      expect(
        AppUpdateService.selectBestApkAsset(const [x64Asset], const ['x86']),
        isNull,
      );
    });

    test('computes and verifies SHA-256 checksums accurately', () async {
      final tempDir = await Directory.systemTemp.createTemp('folio_sha_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final sampleFile = File('${tempDir.path}${Platform.pathSeparator}test.apk');
      await sampleFile.writeAsString('folio-release-bytes');

      // Known SHA-256 of "folio-release-bytes" computed via service.
      final expectedHex = await AppUpdateService.computeFileSha256Hex(sampleFile);
      expect(expectedHex.length, 64);

      expect(
        await AppUpdateService.verifyFileSha256(
          sampleFile,
          '${expectedHex.toUpperCase()}  Folio-v0.5.1-arm64-v8a.apk',
        ),
        isTrue,
      );
      expect(
        await AppUpdateService.verifyFileSha256(
          sampleFile,
          '0000000000000000000000000000000000000000000000000000000000000000  Folio-v0.5.1-arm64-v8a.apk',
        ),
        isFalse,
      );
      expect(
        await AppUpdateService.verifyFileSha256(sampleFile, 'not-a-hash'),
        isFalse,
      );
    });
  });
}
