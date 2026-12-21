import 'dart:convert';
import 'dart:io';

/// The SINGLE authorized network gateway in the entire Folio codebase.
///
/// Security contract enforced here (and verified by test/security_guards_test.dart):
/// 1. Disabled by default: refuses all traffic unless [aiEnabled] is explicitly true.
/// 2. Hardcoded HTTPS host allowlist: `generativelanguage.googleapis.com` ONLY.
/// 3. Path allowlist: `/v1beta/models/<model>:generateContent` only.
/// 4. Zero background traffic, zero telemetry, zero analytics, zero remote assets.
class AiHttpGuard {
  static const String allowedHost = 'generativelanguage.googleapis.com';
  static final RegExp _validModel = RegExp(r'^[a-zA-Z0-9._-]+$');

  /// Validates that [uri] strictly matches the hardcoded Gemini HTTPS endpoint.
  static void validateEndpoint(Uri uri) {
    if (uri.scheme != 'https') {
      throw const AiGuardException('Only HTTPS requests are permitted.');
    }
    if (uri.host != allowedHost) {
      throw AiGuardException(
        'Blocked host "${uri.host}". Only $allowedHost is allowlisted.',
      );
    }
    if (!uri.path.startsWith('/v1beta/models/') ||
        !uri.path.endsWith(':generateContent')) {
      throw const AiGuardException('Blocked endpoint path.');
    }
  }

  /// Sends a single user-triggered, anonymized Gemini request using the user's
  /// own BYOK API key stored in Android Keystore.
  Future<String> generateContent({
    required bool aiEnabled,
    required String apiKey,
    required String model,
    required String systemInstruction,
    required String userPrompt,
    required Map<String, dynamic> anonymizedContextJson,
  }) async {
    if (!aiEnabled) {
      throw const AiGuardException(
        'AI Assistant is disabled. Enable it in Settings to send requests.',
      );
    }
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      throw const AiGuardException(
        'Add your Gemini API key in Settings -> AI Assistant first.',
      );
    }
    final cleanModel = model.trim();
    if (!_validModel.hasMatch(cleanModel)) {
      throw const AiGuardException('Invalid Gemini model name.');
    }

    final uri = Uri(
      scheme: 'https',
      host: allowedHost,
      path: '/v1beta/models/$cleanModel:generateContent',
    );
    validateEndpoint(uri);

    final bodyMap = <String, dynamic>{
      'system_instruction': {
        'parts': [
          {'text': systemInstruction},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text':
                  '$userPrompt\n\nAnonymized financial snapshot (JSON):\n${const JsonEncoder.withIndent('  ').convert(anonymizedContextJson)}',
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.35,
        'maxOutputTokens': 1024,
      },
    };

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.postUrl(uri);
      req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
      req.headers.set('x-goog-api-key', cleanKey);
      req.add(utf8.encode(jsonEncode(bodyMap)));

      final res = await req.close().timeout(const Duration(seconds: 40));
      final raw = await res.transform(utf8.decoder).join();

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw AiGuardException(_friendlyHttpError(res.statusCode, raw));
      }

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw const AiGuardException('AI returned an empty response.');
      }
      final first = candidates.first as Map<String, dynamic>;
      final content = first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List?;
      final buffer = StringBuffer();
      if (parts != null) {
        for (final part in parts) {
          if (part is Map && part['text'] is String) {
            buffer.write(part['text'] as String);
          }
        }
      }
      final text = buffer.toString().trim();
      if (text.isEmpty) {
        throw const AiGuardException('AI returned no readable text.');
      }
      return text;
    } on SocketException {
      throw const AiGuardException(
        'No internet connection. AI features require connectivity; the rest of Folio works offline.',
      );
    } on AiGuardException {
      rethrow;
    } catch (e) {
      throw AiGuardException('AI request failed: $e');
    } finally {
      client.close(force: true);
    }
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

class AiGuardException implements Exception {
  const AiGuardException(this.message);
  final String message;

  @override
  String toString() => message;
}
