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

class PossibleDuplicate {
  const PossibleDuplicate({
    required this.unbilledTxId,
    required this.unbilledMerchant,
    required this.unbilledDate,
    required this.unbilledCategory,
    required this.pdfTx,
    required this.dayGap,
  });

  final int unbilledTxId;
  final String unbilledMerchant;
  final DateTime unbilledDate;
  final String unbilledCategory;
  final ParsedTransaction pdfTx;
  final int dayGap;
}

class ReconciliationResult {
  const ReconciliationResult({
    required this.matched,
    required this.unmatchedPdfTransactions,
    this.possibleDuplicates = const [],
  });

  final List<ReconciledMatch> matched;
  final List<ParsedTransaction> unmatchedPdfTransactions;
  final List<PossibleDuplicate> possibleDuplicates;
}

/// Only unique, exact, same-day identities are eligible for automatic
/// reconciliation. Adjacent-date, same-amount candidates with different
/// merchant text are surfaced strictly as [PossibleDuplicate] suggestions for
/// manual confirmation (preserving category once confirmed).
abstract final class StatementReconciler {
  static ReconciliationResult reconcile({
    required List<CardTransactionEntry> unbilledTransactions,
    required List<ParsedTransaction> parsedPdfTransactions,
    Map<String, String> merchantAliases = const {},
  }) {
    String norm(String raw) {
      final key = raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      return (merchantAliases[key] ?? key)
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'\s+'), ' ');
    }

    String identity(String name, DateTime at, double amount, bool credit) =>
        '${norm(name)}|${at.year}-${at.month}-${at.day}|${(amount * 100).round()}|$credit';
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
    final usedUnbilled = <int>{};
    for (final pdfTx in parsedPdfTransactions) {
      final key = pdfKey(pdfTx);
      final candidates = byKey[key];
      if (pdfTx.merchant.trim().isNotEmpty &&
          counts[key] == 1 &&
          candidates != null &&
          candidates.length == 1) {
        final best = candidates.single;
        usedUnbilled.add(best.id);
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

    final remainingUnbilled = unbilledTransactions
        .where((u) => !usedUnbilled.contains(u.id))
        .toList();
    final possible = findPossibleDuplicates(
      unbilledTransactions: remainingUnbilled,
      pdfTransactions: unmatched,
    );

    return ReconciliationResult(
      matched: matched,
      unmatchedPdfTransactions: unmatched,
      possibleDuplicates: possible,
    );
  }

  /// Finds likely SMS-vs-PDF overlaps with exact amount, same direction, and
  /// posting dates within [maxDays] (even when merchant descriptors differ).
  static List<PossibleDuplicate> findPossibleDuplicates({
    required List<CardTransactionEntry> unbilledTransactions,
    required List<ParsedTransaction> pdfTransactions,
    int maxDays = 3,
  }) {
    final results = <PossibleDuplicate>[];
    for (final pdf in pdfTransactions) {
      final pdfPaise = (pdf.amount * 100).round();
      final pdfDay = DateTime(pdf.date.year, pdf.date.month, pdf.date.day);
      for (final u in unbilledTransactions) {
        if (u.isCredit != pdf.isCredit) continue;
        if ((u.amount * 100).round() != pdfPaise) continue;
        final uDay = DateTime(u.txDate.year, u.txDate.month, u.txDate.day);
        final gap = pdfDay.difference(uDay).inDays.abs();
        if (gap <= maxDays) {
          results.add(
            PossibleDuplicate(
              unbilledTxId: u.id,
              unbilledMerchant: u.merchant,
              unbilledDate: u.txDate,
              unbilledCategory: u.category,
              pdfTx: pdf,
              dayGap: gap,
            ),
          );
        }
      }
    }
    return results;
  }
}
