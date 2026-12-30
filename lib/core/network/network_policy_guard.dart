import 'dart:convert';
import 'dart:io';

/// Only explicit updater requests are permitted.
class NetworkPolicyGuard {
  static final _requests=<({DateTime at,String action,String host})>[];
  static List<({DateTime at,String action,String host})> get recent=>List.unmodifiable(_requests);
  static void clearRecent()=>_requests.clear();
  static void _observe(String action,Uri uri){
    _requests.insert(0,(at:DateTime.now(),action:action,host:uri.host));
    if(_requests.length>20) _requests.removeLast();
  }

  static const String allowedGithubApiHost = 'api.github.com';
  static const String allowedGithubLatestReleasePath =
      '/repos/kumarsujita6/folio/releases/latest';
  static const Set<String> allowedGithubAssetHosts = {
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
  };

  static void _https(Uri uri) {
    if (uri.scheme != 'https' ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment ||
        uri.path.contains('%') ||
        uri.path.contains('..')) {
      throw const NetworkPolicyException('Blocked update address.');
    }
  }

  static void validateGithubReleaseApiEndpoint(Uri uri) {
    _https(uri);
    if (uri.host != allowedGithubApiHost ||
        uri.path != allowedGithubLatestReleasePath ||
        uri.hasQuery) {
      throw const NetworkPolicyException('Blocked update endpoint.');
    }
  }

  static void validateGithubAssetEndpoint(Uri uri) {
    _https(uri);
    final first =
        uri.host == 'github.com' &&
        !uri.hasQuery &&
        RegExp(
          r'^/kumarsujita6/folio/releases/download/(v\d+\.\d+\.\d+)/Folio-\1(?:-arm64-v8a|-armeabi-v7a)?\.apk(?:\.sha256)?$',
        ).hasMatch(uri.path);
    final redirected =
        allowedGithubAssetHosts.contains(uri.host) &&
        uri.host != 'github.com' &&
        RegExp(
          r'^/github-production-release-asset(?:-2e65be)?/\d+/[a-fA-F0-9-]{32,36}$',
        ).hasMatch(uri.path);
    if (!first && !redirected) {
      throw const NetworkPolicyException('Blocked release asset.');
    }
  }

  static Future<String> _readSmall(HttpClientResponse res, int maxBytes) async {
    final bytes = <int>[];
    await for (final chunk in res.timeout(const Duration(seconds: 20))) {
      if (bytes.length + chunk.length > maxBytes) {
        throw const NetworkPolicyException('Response too large.');
      }
      bytes.addAll(chunk);
    }
    return utf8.decode(bytes);
  }

  /// User-triggered GET request for Folio's latest GitHub Release JSON.
  Future<Map<String, dynamic>> getGithubLatestReleaseJson() async {
    final uri = Uri(
      scheme: 'https',
      host: allowedGithubApiHost,
      path: allowedGithubLatestReleasePath,
    );
    validateGithubReleaseApiEndpoint(uri);

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      _observe('Release check',uri);
      final req = await client.getUrl(uri);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      req.headers.set(HttpHeaders.userAgentHeader, 'Folio-Android');

      final res = await req.close().timeout(const Duration(seconds: 20));
      final raw = await _readSmall(res, 1024 * 1024);
      if (res.statusCode != 200) {
        throw NetworkPolicyException(
          res.statusCode == 403 || res.statusCode == 429
              ? 'GitHub rate limit reached. Please try again shortly.'
              : 'Could not check updates (HTTP ${res.statusCode}).',
        );
      }
      return jsonDecode(raw) as Map<String, dynamic>;
    } on SocketException {
      throw const NetworkPolicyException(
        'No internet connection. Connect to check for Folio updates.',
      );
    } on NetworkPolicyException {
      rethrow;
    } catch (_) {
      throw const NetworkPolicyException(
        'Unable to read update information. Please try again.',
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Streams a GitHub Release asset download to [outFile] while computing its
  /// SHA-256 digest incrementally and validating every HTTPS redirect hop.
  Future<void> downloadGithubAssetWithCallback({
    required Uri initialUri,
    required bool Function() isCancelled,
    required Future<void> Function(
      Stream<List<int>> byteStream,
      int contentLength,
    )
    consume,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final response = await openGithubAssetStream(
        client: client,
        initialUri: initialUri,
      );
      if (isCancelled()) {
        throw const NetworkPolicyException('Download cancelled.');
      }
      await consume(response, response.contentLength);
    } finally {
      client.close(force: true);
    }
  }

  /// Fetches a small text asset (such as `.apk.sha256`) strictly from an
  /// allowlisted GitHub Releases asset host over HTTPS.
  Future<String> getGithubAssetText(Uri initialUri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final response = await openGithubAssetStream(
        client: client,
        initialUri: initialUri,
      );
      return await _readSmall(response, 1024);
    } finally {
      client.close(force: true);
    }
  }

  /// User-triggered streaming download for a Folio GitHub Release asset
  /// (`.apk` or `.sha256`), validating every HTTPS redirect host against
  /// [allowedGithubAssetHosts].
  Future<HttpClientResponse> openGithubAssetStream({
    required HttpClient client,
    required Uri initialUri,
    int maxRedirects = 5,
  }) async {
    if (initialUri.host != 'github.com') {
      throw const NetworkPolicyException('Direct CDN requests denied.');
    }
    var current = initialUri;
    for (var hop = 0; hop <= maxRedirects; hop++) {
      validateGithubAssetEndpoint(current);
      _observe('Release asset',current);
      final req = await client.getUrl(current);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.userAgentHeader, 'Folio-Android');

      final res = await req.close().timeout(const Duration(seconds: 25));
      final isRedirect =
          res.statusCode == 301 ||
          res.statusCode == 302 ||
          res.statusCode == 303 ||
          res.statusCode == 307 ||
          res.statusCode == 308;
      if (isRedirect) {
        final location = res.headers.value(HttpHeaders.locationHeader);
        await res.drain<void>();
        if (location == null || location.isEmpty) {
          throw const NetworkPolicyException(
            'Invalid redirect during download.',
          );
        }
        current = current.resolve(location);
        if (current.host == 'github.com') {
          throw const NetworkPolicyException('Unexpected repository redirect.');
        }
        continue;
      }
      if (res.statusCode != 200) {
        await res.drain<void>();
        throw NetworkPolicyException(
          'Download failed (HTTP ${res.statusCode}).',
        );
      }
      return res;
    }
    throw const NetworkPolicyException('Too many redirects during download.');
  }
}

class NetworkPolicyException implements Exception {
  const NetworkPolicyException(this.message);
  final String message;

  @override
  String toString() => message;
}
