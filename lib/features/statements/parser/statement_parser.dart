import 'card_matcher.dart';
import 'fee_anomaly_detector.dart';
import 'header_extractor.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';
import 'transaction_categorizer.dart';
import 'transaction_extractor.dart';

/// Top-level offline statement parser orchestrating header extraction,
/// transaction parsing, keyword categorization, fee/anomaly detection, and
/// auto-matching against the user's saved credit cards.
abstract final class StatementParser {
  static ParsedStatementResult parse({
    required String extractedText,
    List<CardMatchCandidate> candidates = const [],
    int? preferredCardId,
  }) {
    final header = StatementHeaderExtractor.extract(extractedText);
    final fallbackYear = header.statementDate?.year ?? header.dueDate?.year;

    final rawTxs = StatementTransactionExtractor.extract(
      extractedText,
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

    final matchedCard = preferredCardId != null
        ? CardMatchResult(
            cardId: preferredCardId,
            score: 999,
            reason: 'Selected card',
          )
        : CardAutoMatcher.match(
            text: extractedText,
            header: header,
            candidates: candidates,
          );

    return ParsedStatementResult(
      header: header,
      transactions: transactions,
      alerts: analyzed.alerts,
      totalSpend: totalSpend,
      totalCredits: totalCredits,
      totalFees: totalFees,
      matchedCard: matchedCard,
    );
  }
}
