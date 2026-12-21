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

  static const MethodChannel _channel =
      MethodChannel('com.folio.finance/app_updater');

  final NetworkPolicyGuard _guard;

  /// Parses the JSON returned by GitHub's `/repos/kumarsujita6/folio/releases/latest`.
  static AppUpdateInfo? parseLatestReleaseJson(Map<String, dynamic> json) {
    final tagName = (json['tag_name'] as String?)?.trim() ?? '';
    final version = SemVer.tryParse(tagName);
    if (tagName.isEmpty || version == null) return null;

    final assetsRaw = (json['assets'] as List?) ?? const [];
    Map<String, dynamic>? apkAsset;
    Map<String, dynamic>? shaAsset;

    for (final item in assetsRaw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final name = ((m['name'] as String?) ?? '').trim();
      final lower = name.toLowerCase();
      if (lower.endsWith('.apk') && !lower.endsWith('.apk.sha256')) {
        if (apkAsset == null || name.startsWith('Folio-')) {
          apkAsset = m;
        }
      } else if (lower.endsWith('.sha256')) {
        if (shaAsset == null || name.startsWith('Folio-')) {
          shaAsset = m;
        }
      }
    }

    if (apkAsset == null) return null;
    final apkUrl = (apkAsset['browser_download_url'] as String?)?.trim() ?? '';
    final apkName = (apkAsset['name'] as String?)?.trim() ?? 'Folio-$tagName.apk';
    if (apkUrl.isEmpty) return null;

    final sizeBytes = (apkAsset['size'] as num?)?.toInt() ?? 0;
    final shaUrl = (shaAsset?['browser_download_url'] as String?)?.trim();
    final body = ((json['body'] as String?) ?? '').trim();

    return AppUpdateInfo(
      tagName: tagName,
      version: version,
      releaseNotes: body.isEmpty
          ? 'Bug fixes, reliability improvements, and performance updates.'
          : body,
      apkFileName: apkName,
      apkDownloadUrl: apkUrl,
      apkSizeBytes: sizeBytes,
      sha256DownloadUrl:
          (shaUrl != null && shaUrl.isNotEmpty) ? shaUrl : null,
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
      return const InstalledAppVersion(versionName: '0.5.0', versionCode: 10);
    }
    final res = await _channel.invokeMapMethod<String, dynamic>('getAppVersion');
    final versionName = (res?['versionName'] as String?) ?? '0.0.0';
    final versionCode = (res?['versionCode'] as num?)?.toInt() ?? 0;
    return InstalledAppVersion(
      versionName: versionName,
      versionCode: versionCode,
    );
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
    final res = await _channel.invokeMethod<bool>(
      'installApk',
      {'filePath': filePath},
    );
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
    final json = await _guard.getGithubLatestReleaseJson();
    final info = parseLatestReleaseJson(json);
    if (info == null) {
      throw const AppUpdateException(
        'No Android APK asset found on the latest GitHub release.',
      );
    }

    final hasNewer =
        SemVer.isNewerVersion(installed.versionName, info.tagName);
    return CheckUpdateResult(
      status: hasNewer
          ? CheckUpdateStatus.updateAvailable
          : CheckUpdateStatus.upToDate,
      installedVersion: installed,
      update: hasNewer ? info : null,
    );
  }

  /// Streams [info]'s APK into private `<cacheDir>/updates/` and verifies
  /// its `.sha256` checksum when published on the release.
  Future<DownloadedUpdateResult> downloadAndVerify({
    required AppUpdateInfo info,
    required UpdateCancelToken cancelToken,
    required void Function(int received, int total) onProgress,
  }) async {
    await cleanupStaleCache();
    final dirPath = await _getUpdatesCacheDir();
    final safeTag = info.tagName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final outFile = File('$dirPath${Platform.pathSeparator}Folio-$safeTag.apk');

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
          await for (final chunk in byteStream) {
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
        if (expectedHex == null) {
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
        return DownloadedUpdateResult(
          filePath: outFile.path,
          checksumVerified: true,
          checksumNote: 'SHA-256 verified',
        );
      }

      return DownloadedUpdateResult(
        filePath: outFile.path,
        checksumVerified: false,
        checksumNote:
            'No .sha256 file on this release. Android will still verify the release signature matches your installed build.',
      );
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
