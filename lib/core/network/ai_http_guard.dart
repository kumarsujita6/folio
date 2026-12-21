import 'dart:convert';

import 'network_policy_guard.dart';

/// Gemini BYOK wrapper delegating all outbound HTTPS calls exclusively to
/// [NetworkPolicyGuard] (the single network gateway in Folio).
class AiHttpGuard {
  AiHttpGuard({NetworkPolicyGuard? policyGuard})
      : _guard = policyGuard ?? NetworkPolicyGuard();

  static const String allowedHost = NetworkPolicyGuard.allowedGeminiHost;
  final NetworkPolicyGuard _guard;

  /// Validates that [uri] strictly matches the hardcoded Gemini HTTPS endpoint.
  static void validateEndpoint(Uri uri) {
    try {
      NetworkPolicyGuard.validateGeminiEndpoint(uri);
    } on NetworkPolicyException catch (e) {
      throw AiGuardException(e.message);
    }
  }

  Future<String> generateContent({
    required bool aiEnabled,
    required String apiKey,
    required String model,
    required String systemInstruction,
    required String userPrompt,
    required Map<String, dynamic> anonymizedContextJson,
  }) async {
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

    try {
      final raw = await _guard.postGeminiJson(
        aiEnabled: aiEnabled,
        apiKey: apiKey,
        model: model,
        payload: bodyMap,
      );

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
    } on NetworkPolicyException catch (e) {
      throw AiGuardException(e.message);
    } on AiGuardException {
      rethrow;
    } catch (e) {
      throw AiGuardException('AI request failed: $e');
    }
  }
}

class AiGuardException implements Exception {
  const AiGuardException(this.message);
  final String message;

  @override
  String toString() => message;
}
