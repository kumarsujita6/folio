import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib/ and test/ Dart files contain no UTF-8 BOM or mojibake sequences', () {
    const forbiddenSequences = <String>[
      '\u00C2\u00B7', // corrupted middle dot
      '\u00E2\u20AC\u201D', // corrupted em-dash
      '\u00E2\u20AC\u201C', // corrupted en-dash
      '\u00E2\u20AC\u00A2', // corrupted bullet
      '\u00E2\u201A\u00B9', // corrupted rupee sign (cp1252)
      '\u00E2\u00B9', // corrupted rupee sign (short)
      '\u00E2\u20AC\u2122', // corrupted right single quote
      '\u00E2\u20AC\u0153', // corrupted left double quote
      '\u00E2\u20AC\u00A6', // corrupted ellipsis
      '\u00E2\u20AC', // truncated cp1252 prefix
      '\u00C3\u2014', // corrupted multiplication sign
      '\u00E2\u2030\u02C6', // corrupted approx sign
    ];

    final violations = <String>[];
    for (final rootName in const ['lib', 'test']) {
      final root = Directory(rootName);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final bytes = entity.readAsBytesSync();
        if (bytes.length >= 3 &&
            bytes[0] == 0xEF &&
            bytes[1] == 0xBB &&
            bytes[2] == 0xBF) {
          violations.add('${entity.path}: contains UTF-8 BOM');
        }
        final content = utf8.decode(bytes);
        final lines = content.split('\n');
        for (var i = 0; i < lines.length; i++) {
          for (final bad in forbiddenSequences) {
            if (lines[i].contains(bad)) {
              violations.add('${entity.path}:${i + 1}: contains mojibake "$bad"');
            }
          }
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Encoding violations found:\n${violations.join('\n')}',
    );
  });
}
