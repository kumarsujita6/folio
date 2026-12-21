import 'dart:convert';
import 'dart:io';

/// The SINGLE authorized outbound network gateway in the entire Folio codebase.
///
/// Security contract (enforced here and checked by test/security_guards_test.dart):
/// 1. Disabled / manual-only by default: zero background traffic or startup checks.
/// 2. Gemini HTTPS requests: hardcoded allowlist `generativelanguage.googleapis.com`
///    and path `/v1beta/models/<model>:generateContent` only (requires `aiEnabled`).
/// 3. IMAP TLS sockets: port 993 SSL/TLS only, strictly matching the
///    user-configured IMAP host (default `imap.gmail.com`, requires `imapEnabled`).
/// 4. Manual GitHub Releases updater (strictly user-triggered):
///    - `GET https://api.github.com/repos/kumarsujita6/folio/releases/latest`
///    - HTTPS redirects & asset downloads limited strictly to `github.com`
///      (`/kumarsujita6/folio/...`), `objects.githubusercontent.com`, and
///      `release-assets.githubusercontent.com`.
class NetworkPolicyGuard {
  static const String allowedGeminiHost = 'generativelanguage.googleapis.com';
  static const String defaultImapHost = 'imap.gmail.com';
  static const int imapTlsPort = 993;

  static const String allowedGithubApiHost = 'api.github.com';
  static const String allowedGithubLatestReleasePath =
      '/repos/kumarsujita6/folio/releases/latest';
  static const Set<String> allowedGithubAssetHosts = {
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
  };

  static final RegExp _validHost = RegExp(
    r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$',
  );
  static final RegExp _validModel = RegExp(r'^[a-zA-Z0-9._-]+$');

  /// Validates that [uri] strictly matches the hardcoded Gemini HTTPS endpoint.
  static void validateGeminiEndpoint(Uri uri) {
    if (uri.scheme != 'https') {
      throw const NetworkPolicyException('Only HTTPS requests are permitted.');
    }
    if (uri.host != allowedGeminiHost) {
      throw NetworkPolicyException(
        'Blocked host "${uri.host}". Only $allowedGeminiHost is allowlisted.',
      );
    }
    if (!uri.path.startsWith('/v1beta/models/') ||
        !uri.path.endsWith(':generateContent')) {
      throw const NetworkPolicyException('Blocked endpoint path.');
    }
  }

  /// Validates that an IMAP connection uses SSL/TLS port 993 and matches the
  /// user-configured hostname cleanly.
  static String validateImapTarget({
    required bool imapEnabled,
    required String configuredHost,
    required String targetHost,
    required int port,
  }) {
    if (!imapEnabled) {
      throw const NetworkPolicyException(
        'IMAP Email Sync is disabled. Enable it in Settings first.',
      );
    }
    if (port != imapTlsPort) {
      throw NetworkPolicyException(
        'Blocked IMAP port $port. Only TLS port $imapTlsPort is permitted.',
      );
    }
    final cleanConfigured = configuredHost.trim().toLowerCase();
    final cleanTarget = targetHost.trim().toLowerCase();
    if (!_validHost.hasMatch(cleanConfigured)) {
      throw const NetworkPolicyException('Invalid IMAP server hostname.');
    }
    if (cleanTarget != cleanConfigured) {
      throw NetworkPolicyException(
        'Blocked IMAP host "$cleanTarget". Only configured host "$cleanConfigured" is permitted.',
      );
    }
    return cleanTarget;
  }

  /// Validates that [uri] points strictly to Folio's latest GitHub Release API.
  static void validateGithubReleaseApiEndpoint(Uri uri) {
    if (uri.scheme != 'https') {
      throw const NetworkPolicyException('Only HTTPS update checks are permitted.');
    }
    if (uri.host != allowedGithubApiHost ||
        uri.path != allowedGithubLatestReleasePath) {
      throw NetworkPolicyException(
        'Blocked update endpoint "${uri.host}${uri.path}".',
      );
    }
  }

  /// Validates that [uri] points strictly to an HTTPS Folio GitHub Release asset
  /// host (`github.com/kumarsujita6/folio/...` or GitHub's asset CDNs).
  static void validateGithubAssetEndpoint(Uri uri) {
    if (uri.scheme != 'https') {
      throw const NetworkPolicyException('Only HTTPS asset downloads are permitted.');
    }
    if (!allowedGithubAssetHosts.contains(uri.host)) {
      throw NetworkPolicyException(
        'Blocked update asset host "${uri.host}".',
      );
    }
    if (uri.host == 'github.com' &&
        !uri.path.startsWith('/kumarsujita6/folio/')) {
      throw NetworkPolicyException(
        'Blocked GitHub repository path "${uri.path}".',
      );
    }
  }

  /// Sends a single user-triggered, anonymized Gemini request using the user's
  /// BYOK API key stored in Android Keystore.
  Future<String> postGeminiJson({
    required bool aiEnabled,
    required String apiKey,
    required String model,
    required Map<String, dynamic> payload,
  }) async {
    if (!aiEnabled) {
      throw const NetworkPolicyException(
        'AI Assistant is disabled. Enable it in Settings to send requests.',
      );
    }
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      throw const NetworkPolicyException(
        'Add your Gemini API key in Settings -> AI Assistant first.',
      );
    }
    final cleanModel = model.trim();
    if (!_validModel.hasMatch(cleanModel)) {
      throw const NetworkPolicyException('Invalid Gemini model name.');
    }

    final uri = Uri(
      scheme: 'https',
      host: allowedGeminiHost,
      path: '/v1beta/models/$cleanModel:generateContent',
    );
    validateGeminiEndpoint(uri);

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.postUrl(uri);
      req.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      req.headers.set('x-goog-api-key', cleanKey);
      req.add(utf8.encode(jsonEncode(payload)));

      final res = await req.close().timeout(const Duration(seconds: 40));
      final raw = await res.transform(utf8.decoder).join();

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw NetworkPolicyException(_friendlyHttpError(res.statusCode, raw));
      }
      return raw;
    } on SocketException {
      throw const NetworkPolicyException(
        'No internet connection. AI features require connectivity; the rest of Folio works offline.',
      );
    } on NetworkPolicyException {
      rethrow;
    } catch (e) {
      throw NetworkPolicyException('AI request failed: $e');
    } finally {
      client.close(force: true);
    }
  }

  /// Opens a TLS socket strictly to the user's configured IMAP host on port 993.
  Future<SecureSocket> connectImapTls({
    required bool imapEnabled,
    required String configuredHost,
    String? targetHost,
    int port = imapTlsPort,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final host = validateImapTarget(
      imapEnabled: imapEnabled,
      configuredHost: configuredHost,
      targetHost: targetHost ?? configuredHost,
      port: port,
    );
    return SecureSocket.connect(host, port, timeout: timeout);
  }

  /// User-triggered GET request for Folio's latest GitHub Release JSON.
  Future<Map<String, dynamic>> getGithubLatestReleaseJson() async {
    final uri = Uri(
      scheme: 'https',
      host: allowedGithubApiHost,
      path: allowedGithubLatestReleasePath,
    );
    validateGithubReleaseApiEndpoint(uri);

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.getUrl(uri);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      req.headers.set(HttpHeaders.userAgentHeader, 'Folio-Android');

      final res = await req.close().timeout(const Duration(seconds: 20));
      final raw = await res.transform(utf8.decoder).join();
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
    ) consume,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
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
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final response = await openGithubAssetStream(
        client: client,
        initialUri: initialUri,
      );
      return await response.transform(utf8.decoder).join();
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
    var current = initialUri;
    for (var hop = 0; hop <= maxRedirects; hop++) {
      validateGithubAssetEndpoint(current);
      final req = await client.getUrl(current);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.userAgentHeader, 'Folio-Android');

      final res = await req.close().timeout(const Duration(seconds: 25));
      final isRedirect = res.statusCode == 301 ||
          res.statusCode == 302 ||
          res.statusCode == 303 ||
          res.statusCode == 307 ||
          res.statusCode == 308;
      if (isRedirect) {
        final location = res.headers.value(HttpHeaders.locationHeader);
        await res.drain<void>();
        if (location == null || location.isEmpty) {
          throw const NetworkPolicyException('Invalid redirect during download.');
        }
        current = current.resolve(location);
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

  String _friendlyHttpError(int statusCode, String raw) {
    if (statusCode == 400 || statusCode == 403) {
      return 'Gemini rejected the request ($statusCode). Check your API key and model name.';
    }
    if (statusCode == 404) {
      return 'Model not found (404). Try updating the model name in Settings -> AI Assistant.';
    }
    if (statusCode == 429) {
      return 'Rate limit reached (429). Wait a moment and try again.';
    }
    return 'Gemini API error ($statusCode). ${raw.length > 140 ? raw.substring(0, 140) : raw}';
  }
}

class NetworkPolicyException implements Exception {
  const NetworkPolicyException(this.message);
  final String message;

  @override
  String toString() => message;
}
