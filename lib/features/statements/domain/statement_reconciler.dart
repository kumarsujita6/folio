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

/// Only unique, exact, same-day identities are eligible for reconciliation.
abstract final class StatementReconciler {
  static ReconciliationResult reconcile({
    required List<CardTransactionEntry> unbilledTransactions,
    required List<ParsedTransaction> parsedPdfTransactions,
  }) {
    String identity(String name, DateTime at, double amount, bool credit) =>
        '${name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}|${at.year}-${at.month}-${at.day}|${(amount * 100).round()}|$credit';
    String pdfKey(ParsedTransaction t) =>
        identity(t.merchant, t.date, t.amount, t.isCredit);
    final byKey = <String, List<CardTransactionEntry>>{};
    final counts = <String, int>{};
    for (final t in unbilledTransactions) {
      (byKey[identity(t.merchant, t.txDate, t.amount, t.isCredit)] ??= []).add(
        t,
      );
    }
    for (final t in parsedPdfTransactions) {
      counts.update(pdfKey(t), (v) => v + 1, ifAbsent: () => 1);
    }
    final matched = <ReconciledMatch>[];
    final unmatched = <ParsedTransaction>[];
    for (final pdfTx in parsedPdfTransactions) {
      final key = pdfKey(pdfTx);
      final candidates = byKey[key];
      if (pdfTx.merchant.trim().isNotEmpty &&
          counts[key] == 1 &&
          candidates != null &&
          candidates.length == 1) {
        final best = candidates.single;
        // Preserve manual/edited category when it isn't the generic "Other" fallback.
        final keepCategory = best.category != StatementCategories.other
            ? best.category
            : pdfTx.category;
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
