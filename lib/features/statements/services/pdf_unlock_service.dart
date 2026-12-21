import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

sealed class PdfUnlockResult {
  const PdfUnlockResult();
}

final class PdfUnlockSuccess extends PdfUnlockResult {
  const PdfUnlockSuccess({required this.text, required this.pageCount});
  final String text;
  final int pageCount;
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
    // Preserve horizontal row alignment for Indian bank statement tables.
    final layoutText = extractor.extractText(layoutText: true);
    final text = layoutText.trim().isNotEmpty
        ? layoutText
        : extractor.extractText();
    return PdfUnlockSuccess(text: text, pageCount: pageCount);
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
