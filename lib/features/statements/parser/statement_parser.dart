import 'card_matcher.dart';
import 'fee_anomaly_detector.dart';
import 'header_extractor.dart';
import 'pdf_text_normalizer.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';
import 'transaction_categorizer.dart';
import 'transaction_extractor.dart';

/// Top-level offline statement parser orchestrating `C`-rupee normalization,
/// header extraction, scoped transaction parsing, keyword categorization,
/// fee/anomaly detection, auto-matching, and RAM-only diagnostic preview.
abstract final class StatementParser {
  static ParsedStatementResult parse({
    required String extractedText,
    String? fileName,
    List<CardMatchCandidate> candidates = const [],
    int? preferredCardId,
    String extractionMode = 'lines',
    int pageCount = 0,
    bool includeDiagnosticPreview = false,
  }) {
    final normalized = PdfTextNormalizer.normalize(extractedText);
    final header = StatementHeaderExtractor.extract(
      normalized,
      fileName: fileName,
    );
    final fallbackYear = header.statementDate?.year ?? header.dueDate?.year;

    final rawTxs = StatementTransactionExtractor.extract(
      normalized,
      fallbackYear: fallbackYear,
    );

    final categorized = rawTxs
        .map((tx) => tx.copyWith(category: TransactionCategorizer.categorize(tx)))
        .toList();

    final analyzed = FeeAnomalyDetector.analyze(categorized);
    final transactions = analyzed.transactions;

    double totalSpend = 0;
    double totalCredits = 0;
    double totalFees = 0;
    for (final tx in transactions) {
      if (tx.isCredit) {
        totalCredits += tx.amount;
      } else {
        totalSpend += tx.amount;
        if (StatementTextUtils.matchFeeReason(tx.merchant) != null) {
          totalFees += tx.amount;
        }
      }
    }

    CardMatchResult? matchedCard;
    if (preferredCardId != null) {
      final last4Owner = header.last4 != null
          ? candidates.where((c) => c.last4 == header.last4).firstOrNull
          : null;
      matchedCard = CardMatchResult(
        cardId: last4Owner?.id ?? preferredCardId,
        score: 999,
        reason: last4Owner != null
            ? 'Card \u2022\u2022 ${header.last4}'
            : 'Selected card',
      );
    } else {
      matchedCard = CardAutoMatcher.match(
        text: normalized,
        header: header,
        candidates: candidates,
        fileName: fileName,
      );
    }

    final preview = includeDiagnosticPreview
        ? (normalized.length > 3000
            ? normalized.substring(0, 3000)
            : normalized)
        : null;

    return ParsedStatementResult(
      header: header,
      transactions: transactions,
      alerts: analyzed.alerts,
      totalSpend: totalSpend,
      totalCredits: totalCredits,
      totalFees: totalFees,
      matchedCard: matchedCard,
      extractionMode: extractionMode,
      pageCount: pageCount,
      charCount: normalized.length,
      diagnosticPreview: preview,
    );
  }
}
