import 'dart:async';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';

import '../../core/network/network_policy_guard.dart';
import 'app_update_models.dart';

/// User-triggered native in-app APK updater powered by GitHub Releases
/// (`kumarsujita6/folio`).
///
/// Privacy & security guarantees:
/// - Zero background requests and zero automatic startup checks.
/// - All HTTP calls pass exclusively through [NetworkPolicyGuard].
/// - Downloads stream directly into private app cache (`cacheDir/updates/`).
/// - Verifies `.sha256` checksum digest when published on the release.
class AppUpdateService {
  AppUpdateService({NetworkPolicyGuard? policyGuard})
    : _guard = policyGuard ?? NetworkPolicyGuard();

  static const MethodChannel _channel = MethodChannel(
    'com.folio.finance/app_updater',
  );

  final NetworkPolicyGuard _guard;

  static const List<String> _knownAbiTags = [
    'arm64-v8a',
    'armeabi-v7a',
    'x86_64',
    'x86',
  ];

  static bool _containsAbiTag(String lowerFileName, String lowerAbi) {
    if (lowerAbi == 'x86') {
      return RegExp(r'(^|[^a-z0-9])x86([^a-z0-9_]|$)').hasMatch(lowerFileName);
    }
    return lowerFileName.contains(lowerAbi);
  }

  static String? detectApkArchitecture(String fileName) {
    final lower = fileName.toLowerCase();
    for (final tag in _knownAbiTags) {
      if (_containsAbiTag(lower, tag)) return tag;
    }
    if (lower.contains('universal')) return 'universal';
    return null;
  }

  /// Selects the best matching APK asset for [supportedAbis] (ordered by
  /// Android's preferred ABI priority, index 0 first).
  ///
  /// Falls back to an explicit `universal` APK or a generic legacy APK without
  /// incompatible ABI tags. Returns `null` when only incompatible ABI APKs exist.
  static ReleaseAsset? selectBestApkAsset(
    List<ReleaseAsset> assets,
    List<String> supportedAbis,
  ) {
    final apkAssets = assets
        .where(
          (a) =>
              a.name.trim().toLowerCase().endsWith('.apk') &&
              a.downloadUrl.trim().isNotEmpty,
        )
        .toList();
    if (apkAssets.isEmpty) return null;

    apkAssets.sort((a, b) {
      final aFolio = a.name.startsWith('Folio-') ? 0 : 1;
      final bFolio = b.name.startsWith('Folio-') ? 0 : 1;
      return aFolio.compareTo(bFolio);
    });

    // 1. Walk device-supported ABIs in preferred priority order.
    for (final rawAbi in supportedAbis) {
      final abi = rawAbi.trim().toLowerCase();
      if (abi.isEmpty) continue;
      for (final asset in apkAssets) {
        if (_containsAbiTag(asset.name.toLowerCase(), abi)) {
          return asset;
        }
      }
    }

    // 2. Fallback to explicit universal build.
    for (final asset in apkAssets) {
      if (asset.name.toLowerCase().contains('universal')) {
        return asset;
      }
    }

    // 3. Fallback to legacy generic APK containing no ABI-specific tag.
    for (final asset in apkAssets) {
      final lower = asset.name.toLowerCase();
      final hasAbiTag = _knownAbiTags.any((t) => _containsAbiTag(lower, t));
      if (!hasAbiTag) {
        return asset;
      }
    }

    // 4. Only incompatible ABI APKs exist.
    return null;
  }

  /// Locates the exact paired `<apkFileName>.sha256` asset (case-insensitive).
  static ReleaseAsset? findPairedSha256Asset(
    List<ReleaseAsset> assets,
    String apkFileName,
  ) {
    final expected = '${apkFileName.trim().toLowerCase()}.sha256';
    for (final asset in assets) {
      if (asset.name.trim().toLowerCase() == expected &&
          asset.downloadUrl.trim().isNotEmpty) {
        return asset;
      }
    }
    return null;
  }

  /// Parses the JSON returned by GitHub's `/repos/kumarsujita6/folio/releases/latest`.
  ///
  /// Throws [AppUpdateException] when APK assets exist but none is compatible
  /// with [supportedAbis].
  static AppUpdateInfo? parseLatestReleaseJson(
    Map<String, dynamic> json, {
    List<String> supportedAbis = const [],
  }) {
    final tagName = (json['tag_name'] as String?)?.trim() ?? '';
    final version = SemVer.tryParse(tagName);
    if (tagName.isEmpty || version == null) return null;

    final assetsRaw = (json['assets'] as List?) ?? const [];
    final assets = <ReleaseAsset>[];
    for (final item in assetsRaw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final name = ((m['name'] as String?) ?? '').trim();
      final url = ((m['browser_download_url'] as String?) ?? '').trim();
      if (name.isEmpty || url.isEmpty) continue;
      assets.add(
        ReleaseAsset(
          name: name,
          downloadUrl: url,
          sizeBytes: (m['size'] as num?)?.toInt() ?? 0,
        ),
      );
    }

    final hasAnyApk = assets.any((a) => a.name.toLowerCase().endsWith('.apk'));
    if (!hasAnyApk) return null;

    final apkAsset = selectBestApkAsset(assets, supportedAbis);
    if (apkAsset == null) {
      final primaryAbi = supportedAbis
          .map((e) => e.trim())
          .firstWhere((e) => e.isNotEmpty, orElse: () => 'unknown');
      throw AppUpdateException(
        'No compatible APK found for your device architecture ($primaryAbi).',
      );
    }

    final shaAsset = findPairedSha256Asset(assets, apkAsset.name);
    final body = ((json['body'] as String?) ?? '').trim();

    return AppUpdateInfo(
      tagName: tagName,
      version: version,
      releaseNotes: body.isEmpty
          ? 'Bug fixes, reliability improvements, and performance updates.'
          : body,
      apkFileName: apkAsset.name,
      apkDownloadUrl: apkAsset.downloadUrl,
      apkSizeBytes: apkAsset.sizeBytes,
      architecture: detectApkArchitecture(apkAsset.name),
      sha256DownloadUrl: shaAsset?.downloadUrl,
    );
  }

  /// Extracts a 64-char hex SHA-256 digest from raw `sha256sum` text or plain hex.
  static String? extractSha256Hex(String raw) {
    final match = RegExp(r'\b([a-fA-F0-9]{64})\b').firstMatch(raw);
    return match?.group(1)?.toLowerCase();
  }

  /// Computes SHA-256 of [file] and verifies it against [expectedRaw].
  static Future<bool> verifyFileSha256(File file, String expectedRaw) async {
    final expected = extractSha256Hex(expectedRaw);
    if (expected == null) return false;
    final actual = await computeFileSha256Hex(file);
    return actual == expected;
  }

  /// Streams [file] through `Sha256` from `cryptography` (low memory usage).
  static Future<String> computeFileSha256Hex(File file) async {
    final sink = Sha256().newHashSink();
    await for (final chunk in file.openRead()) {
      sink.add(chunk);
    }
    sink.close();
    final hash = await sink.hash();
    final buf = StringBuffer();
    for (final b in hash.bytes) {
      buf.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

  Future<InstalledAppVersion> getInstalledVersion() async {
    if (!Platform.isAndroid) {
      return const InstalledAppVersion(versionName: '0.5.1', versionCode: 11);
    }
    final res = await _channel.invokeMapMethod<String, dynamic>(
      'getAppVersion',
    );
    final versionName = (res?['versionName'] as String?) ?? '0.0.0';
    final versionCode = (res?['versionCode'] as num?)?.toInt() ?? 0;
    return InstalledAppVersion(
      versionName: versionName,
      versionCode: versionCode,
    );
  }

  /// Returns Android's `Build.SUPPORTED_ABIS` ordered by preferred priority.
  Future<List<String>> getSupportedAbis() async {
    if (!Platform.isAndroid) {
      return const ['arm64-v8a'];
    }
    try {
      final res = await _channel.invokeListMethod<String>('getSupportedAbis');
      if (res == null || res.isEmpty) return const [];
      return res.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> canRequestPackageInstalls() async {
    if (!Platform.isAndroid) return false;
    final res = await _channel.invokeMethod<bool>('canRequestPackageInstalls');
    return res ?? false;
  }

  Future<void> openUnknownSourcesSettings() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod<bool>('openUnknownSourcesSettings');
  }

  Future<bool> installApk(String filePath) async {
    if (!Platform.isAndroid) return false;
    final res = await _channel.invokeMethod<bool>('installApk', {
      'filePath': filePath,
    });
    return res ?? false;
  }

  Future<String> _getUpdatesCacheDir() async {
    final path = await _channel.invokeMethod<String>('getUpdatesCacheDir');
    if (path == null || path.isEmpty) {
      throw const AppUpdateException('Unable to access app update cache.');
    }
    return path;
  }

  /// Removes stale cached APK files inside `<cacheDir>/updates/`.
  /// Safe to call locally (performs zero network traffic).
  Future<void> cleanupStaleCache() async {
    if (!Platform.isAndroid) return;
    try {
      final dirPath = await _getUpdatesCacheDir();
      final dir = Directory(dirPath);
      if (!dir.existsSync()) return;
      for (final entity in dir.listSync()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
          try {
            entity.deleteSync();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  /// Strictly user-triggered check against `api.github.com`.
  Future<CheckUpdateResult> checkForUpdates() async {
    final installed = await getInstalledVersion();
    final supportedAbis = await getSupportedAbis();
    final json = await _guard.getGithubLatestReleaseJson();
    final info = parseLatestReleaseJson(json, supportedAbis: supportedAbis);
    if (info == null) {
      throw const AppUpdateException(
        'No Android APK asset found on the latest GitHub release.',
      );
    }

    final hasNewer = SemVer.isNewerVersion(installed.versionName, info.tagName);
    return CheckUpdateResult(
      status: hasNewer
          ? CheckUpdateStatus.updateAvailable
          : CheckUpdateStatus.upToDate,
      installedVersion: installed,
      update: hasNewer ? info : null,
    );
  }

  /// Streams [info]'s APK into private `<cacheDir>/updates/` and verifies
  /// its paired `.sha256` checksum when published on the release.
  Future<DownloadedUpdateResult> downloadAndVerify({
    required AppUpdateInfo info,
    required UpdateCancelToken cancelToken,
    required void Function(int received, int total) onProgress,
  }) async {
    if (!info.hasChecksum ||
        info.sha256DownloadUrl != '${info.apkDownloadUrl}.sha256' ||
        !info.apkDownloadUrl.endsWith('/${info.tagName}/${info.apkFileName}')) {
      throw const AppUpdateException('Missing or mismatched release checksum.');
    }
    await cleanupStaleCache();
    final dirPath = await _getUpdatesCacheDir();
    final sanitizedName = info.apkFileName.replaceAll(
      RegExp(r'[^a-zA-Z0-9._-]'),
      '_',
    );
    final safeTag = info.tagName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final targetName = sanitizedName.toLowerCase().endsWith('.apk')
        ? sanitizedName
        : 'Folio-$safeTag.apk';
    final outFile = File('$dirPath${Platform.pathSeparator}$targetName');

    IOSink? sink;
    try {
      final apkUri = Uri.parse(info.apkDownloadUrl);
      final hashSink = Sha256().newHashSink();
      var received = 0;
      var expectedTotal = info.apkSizeBytes;

      await _guard.downloadGithubAssetWithCallback(
        initialUri: apkUri,
        isCancelled: () => cancelToken.isCancelled,
        consume: (byteStream, contentLength) async {
          if (contentLength > 0) expectedTotal = contentLength;
          sink = outFile.openWrite();
          await for (final chunk in byteStream.timeout(
            const Duration(seconds: 45),
          )) {
            if (received + chunk.length > 256 * 1024 * 1024) {
              throw const AppUpdateException('Package too large.');
            }
            if (cancelToken.isCancelled) {
              throw const AppUpdateCancelledException();
            }
            sink!.add(chunk);
            hashSink.add(chunk);
            received += chunk.length;
            onProgress(received, expectedTotal);
          }
          await sink!.flush();
          await sink!.close();
          sink = null;
        },
      );
      hashSink.close();

      if (info.hasChecksum) {
        final shaUri = Uri.parse(info.sha256DownloadUrl!);
        final shaText = await _guard.getGithubAssetText(shaUri);
        final expectedHex = extractSha256Hex(shaText);
        if (expectedHex == null ||
            (shaText.trim().split(RegExp(r'\s+')).length > 1 &&
                shaText.trim().split(RegExp(r'\s+')).last !=
                    info.apkFileName)) {
          _safeDelete(outFile);
          throw const AppUpdateException(
            'Could not parse release SHA-256 checksum file. Download aborted.',
          );
        }
        final digest = await hashSink.hash();
        final actualHex = digest.bytes
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join();
        if (actualHex != expectedHex) {
          _safeDelete(outFile);
          throw const AppUpdateException(
            'SHA-256 checksum mismatch! The downloaded APK was deleted for safety.',
          );
        }
        final valid = await _channel.invokeMethod<bool>('verifyApk', {
          'filePath': outFile.path,
          'version': info.tagName.replaceFirst(RegExp('^v'), ''),
        });
        if (valid != true) {
          _safeDelete(outFile);
          throw const AppUpdateException(
            'Package, version or signing identity mismatch.',
          );
        }
        return DownloadedUpdateResult(
          filePath: outFile.path,
          checksumVerified: true,
          checksumNote: 'SHA-256 verified',
        );
      }

      throw const AppUpdateException('Verified checksum required.');
    } on AppUpdateCancelledException {
      _safeDelete(outFile);
      rethrow;
    } on NetworkPolicyException catch (e) {
      _safeDelete(outFile);
      throw AppUpdateException(e.message);
    } on AppUpdateException {
      _safeDelete(outFile);
      rethrow;
    } on SocketException {
      _safeDelete(outFile);
      throw const AppUpdateException(
        'Connection interrupted during download. Please retry.',
      );
    } catch (_) {
      _safeDelete(outFile);
      throw const AppUpdateException(
        'Update download failed. Please check your connection and retry.',
      );
    } finally {
      try {
        await sink?.close();
      } catch (_) {}
    }
  }

  void _safeDelete(File file) {
    try {
      if (file.existsSync()) file.deleteSync();
    } catch (_) {}
  }
}

class AppUpdateException implements Exception {
  const AppUpdateException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AppUpdateCancelledException implements Exception {
  const AppUpdateCancelledException();
}
