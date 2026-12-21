import '../../../data/db/app_database.dart';
import '../parser/statement_models.dart';

/// Pairs an existing unbilled `CardTransactionEntry` with a newly parsed PDF
/// statement transaction so user-edited categories are preserved on merge.
class ReconciledMatch {
  const ReconciledMatch({
    required this.unbilledTxId,
    required this.pdfTx,
    required this.preservedCategory,
  });

  final int unbilledTxId;
  final ParsedTransaction pdfTx;
  final String preservedCategory;
}

class ReconciliationResult {
  const ReconciliationResult({
    required this.matched,
    required this.unmatchedPdfTransactions,
  });

  final List<ReconciledMatch> matched;
  final List<ParsedTransaction> unmatchedPdfTransactions;
}

/// Automatically merges unbilled (`statementId == null`) card transactions
/// into an imported PDF statement when `amount` matches within INR 1.00 and
/// `txDate` is within +/- 3 days, preventing duplicate ledger entries.
abstract final class StatementReconciler {
  static const double amountTolerance = 1.0;
  static const int dateToleranceDays = 3;

  static ReconciliationResult reconcile({
    required List<CardTransactionEntry> unbilledTransactions,
    required List<ParsedTransaction> parsedPdfTransactions,
  }) {
    final usedUnbilledIds = <int>{};
    final matched = <ReconciledMatch>[];
    final unmatched = <ParsedTransaction>[];

    for (final pdfTx in parsedPdfTransactions) {
      CardTransactionEntry? best;
      int bestDayDiff = 999;
      double bestAmtDiff = 999;

      final pdfDay = DateTime(pdfTx.date.year, pdfTx.date.month, pdfTx.date.day);

      for (final unbilled in unbilledTransactions) {
        if (usedUnbilledIds.contains(unbilled.id)) continue;
        if (unbilled.isCredit != pdfTx.isCredit) continue;

        final amtDiff = (unbilled.amount - pdfTx.amount).abs();
        if (amtDiff > amountTolerance) continue;

        final uDay = DateTime(
          unbilled.txDate.year,
          unbilled.txDate.month,
          unbilled.txDate.day,
        );
        final dayDiff = (uDay.difference(pdfDay).inDays).abs();
        if (dayDiff > dateToleranceDays) continue;

        final isBetter = dayDiff < bestDayDiff ||
            (dayDiff == bestDayDiff && amtDiff < bestAmtDiff);
        if (isBetter) {
          best = unbilled;
          bestDayDiff = dayDiff;
          bestAmtDiff = amtDiff;
        }
      }

      if (best != null) {
        usedUnbilledIds.add(best.id);
        // Preserve manual/edited category when it isn't the generic "Other" fallback.
        final keepCategory =
            best.category != StatementCategories.other ? best.category : pdfTx.category;
        matched.add(
          ReconciledMatch(
            unbilledTxId: best.id,
            pdfTx: pdfTx,
            preservedCategory: keepCategory,
          ),
        );
      } else {
        unmatched.add(pdfTx);
      }
    }

    return ReconciliationResult(
      matched: matched,
      unmatchedPdfTransactions: unmatched,
    );
  }
}
