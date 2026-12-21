import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

sealed class PdfUnlockResult {
  const PdfUnlockResult();
}

final class PdfUnlockSuccess extends PdfUnlockResult {
  const PdfUnlockSuccess({
    required this.text,
    required this.pageCount,
    this.fallbackLayoutText = '',
    this.extractionMode = 'lines',
  });

  final String text;
  final String fallbackLayoutText;
  final int pageCount;
  final String extractionMode; // 'lines' or 'layout'
}

final class PdfPasswordRequired extends PdfUnlockResult {
  const PdfPasswordRequired({required this.wasWrongPassword});
  final bool wasWrongPassword;
}

final class PdfUnlockError extends PdfUnlockResult {
  const PdfUnlockError(this.message);
  final String message;
}

class _PdfIsolateRequest {
  const _PdfIsolateRequest({
    required this.bytes,
    this.password,
  });

  final Uint8List bytes;
  final String? password;
}

/// Reconstructs horizontally aligned statement rows by grouping extracted
/// [TextLine] chunks within a vertical Y-tolerance (~5 pt) and sorting each row
/// left-to-right by `bounds.left`.
String _extractCoordinateSortedLines(PdfTextExtractor extractor, int pageCount) {
  const double yTolerance = 5.0;
  final buffer = StringBuffer();

  for (var pageIdx = 0; pageIdx < pageCount; pageIdx++) {
    final textLines = extractor.extractTextLines(
      startPageIndex: pageIdx,
      endPageIndex: pageIdx,
    );
    if (textLines.isEmpty) continue;

    final sorted = List<TextLine>.from(textLines)
      ..sort((a, b) {
        final topDiff = a.bounds.top.compareTo(b.bounds.top);
        if (topDiff != 0) return topDiff;
        return a.bounds.left.compareTo(b.bounds.left);
      });

    final rows = <List<TextLine>>[];
    final rowAnchorTops = <double>[];

    for (final line in sorted) {
      final text = line.text.trim();
      if (text.isEmpty) continue;

      var placed = false;
      for (var r = 0; r < rows.length; r++) {
        if ((line.bounds.top - rowAnchorTops[r]).abs() <= yTolerance) {
          rows[r].add(line);
          placed = true;
          break;
        }
      }
      if (!placed) {
        rows.add([line]);
        rowAnchorTops.add(line.bounds.top);
      }
    }

    for (final row in rows) {
      row.sort((a, b) => a.bounds.left.compareTo(b.bounds.left));
      final joined = row.map((l) => l.text.trim()).join('  ');
      if (joined.trim().isNotEmpty) {
        buffer.writeln(joined);
      }
    }
    buffer.writeln();
  }

  return buffer.toString();
}

/// Top-level isolate entry point for decrypting and extracting statement text
/// off the main UI thread so animations and haptics stay 120Hz smooth.
PdfUnlockResult _extractPdfInIsolate(_PdfIsolateRequest req) {
  PdfDocument? doc;
  try {
    doc = PdfDocument(
      inputBytes: req.bytes,
      password: req.password,
    );
    final pageCount = doc.pages.count;
    final extractor = PdfTextExtractor(doc);

    final lineGrouped = _extractCoordinateSortedLines(extractor, pageCount);
    final layoutText = extractor.extractText(layoutText: true);

    if (lineGrouped.trim().isNotEmpty) {
      return PdfUnlockSuccess(
        text: lineGrouped,
        fallbackLayoutText: layoutText,
        pageCount: pageCount,
        extractionMode: 'lines',
      );
    }

    final fallback = layoutText.trim().isNotEmpty
        ? layoutText
        : extractor.extractText();
    return PdfUnlockSuccess(
      text: fallback,
      pageCount: pageCount,
      extractionMode: 'layout',
    );
  } on ArgumentError catch (e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('password') || msg.contains('encrypted')) {
      return PdfPasswordRequired(
        wasWrongPassword: req.password != null && req.password!.isNotEmpty,
      );
    }
    return PdfUnlockError('Could not read PDF file: ${e.message ?? e}');
  } catch (e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('password') || msg.contains('encrypted')) {
      return PdfPasswordRequired(
        wasWrongPassword: req.password != null && req.password!.isNotEmpty,
      );
    }
    return PdfUnlockError('Failed to parse PDF: $e');
  } finally {
    doc?.dispose();
  }
}

/// Local, zero-network PDF unlocker and text extractor backed by `compute`.
class PdfUnlockService {
  /// Attempts to decrypt and extract text from in-memory [bytes] inside a
  /// background Dart isolate.
  Future<PdfUnlockResult> extractText({
    required Uint8List bytes,
    String? password,
  }) {
    return compute(
      _extractPdfInIsolate,
      _PdfIsolateRequest(bytes: bytes, password: password),
    );
  }
}
