import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Detects hidden fees, interest/GST charges, duplicate transactions, and
/// unusually large single purchases (>35% of total statement spend).
abstract final class FeeAnomalyDetector {
  static const double largeTransactionThreshold = 0.35;

  static ({List<ParsedTransaction> transactions, List<FeeAlert> alerts})
      analyze(List<ParsedTransaction> input) {
    final updated = List<ParsedTransaction>.from(input);
    final alerts = <FeeAlert>[];

    double totalSpend = 0;
    int debitCount = 0;
    final seenByKey = <String, List<int>>{};

    for (var i = 0; i < updated.length; i++) {
      final tx = updated[i];
      if (!tx.isCredit) {
        totalSpend += tx.amount;
        debitCount++;

        final dayKey =
            '${tx.date.year}-${tx.date.month}-${tx.date.day}|${StatementTextUtils.normalizeMerchant(tx.merchant)}|${tx.amount.toStringAsFixed(2)}';
        seenByKey.putIfAbsent(dayKey, () => []).add(i);
      }

      // 1. Explicit fees, interest, GST, overlimit, forex markup
      final feeReason = StatementTextUtils.matchFeeReason(tx.merchant);
      if (feeReason != null && !tx.isCredit) {
        updated[i] = tx.copyWith(
          category: StatementCategories.feesInterest,
          isFlaggedFee: true,
          flagReason: feeReason,
        );
        alerts.add(
          FeeAlert(
            type: FeeAlertType.feeOrCharge,
            title: feeReason,
            detail: tx.merchant,
            amount: tx.amount,
            transactionIndex: i,
          ),
        );
      }
    }

    // 2. Duplicate charges (same merchant + exact amount on the same day)
    for (final indices in seenByKey.values) {
      if (indices.length < 2) continue;
      for (final idx in indices.skip(1)) {
        final tx = updated[idx];
        final reason = tx.flagReason.isEmpty
            ? 'Possible duplicate charge'
            : '${tx.flagReason} \u00B7 Possible duplicate';
        updated[idx] = tx.copyWith(
          isFlaggedFee: true,
          flagReason: reason,
        );
        alerts.add(
          FeeAlert(
            type: FeeAlertType.duplicateCharge,
            title: 'Duplicate charge',
            detail:
                '${tx.merchant} charged twice on ${tx.date.day}/${tx.date.month}',
            amount: tx.amount,
            transactionIndex: idx,
          ),
        );
      }
    }

    // 3. Unusually large single transaction (>35% of total statement spend)
    if (totalSpend > 0 && debitCount >= 2) {
      for (var i = 0; i < updated.length; i++) {
        final tx = updated[i];
        if (tx.isCredit) continue;
        final share = tx.amount / totalSpend;
        if (share > largeTransactionThreshold) {
          final pct = (share * 100).round();
          final reason = tx.flagReason.isEmpty
              ? 'Large spend ($pct% of statement)'
              : '${tx.flagReason} \u00B7 $pct% of statement';
          updated[i] = tx.copyWith(
            isFlaggedFee: true,
            flagReason: reason,
          );
          alerts.add(
            FeeAlert(
              type: FeeAlertType.largeTransaction,
              title: 'Large transaction ($pct%)',
              detail: '${tx.merchant} accounts for $pct% of statement spend',
              amount: tx.amount,
              transactionIndex: i,
            ),
          );
        }
      }
    }

    return (transactions: updated, alerts: alerts);
  }
}
