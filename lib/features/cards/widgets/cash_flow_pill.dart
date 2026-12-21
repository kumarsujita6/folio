import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/utils/cash_flow_utils.dart';
import '../../../core/utils/currency_formatter.dart';

/// Sleek Cash-Flow Check pill comparing total Bank balances against
/// Remaining Monthly Dues (Cards + EMIs).
class CashFlowPill extends StatelessWidget {
  const CashFlowPill({
    super.key,
    required this.summary,
    this.onTap,
  });

  final CashFlowSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = switch (summary.status) {
      CashFlowStatus.covered when summary.totalRemainingDue <= 0 => (
          FolioColors.emerald,
          Icons.verified_rounded,
          'All dues cleared \u00B7 ${CurrencyFormatter.formatCompact(summary.totalBankBalance)} liquid',
        ),
      CashFlowStatus.covered => (
          FolioColors.emerald,
          Icons.check_circle_rounded,
          'Covered \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)} buffer',
        ),
      CashFlowStatus.tight => (
          FolioColors.amber,
          Icons.warning_amber_rounded,
          'Tight buffer \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)} left',
        ),
      CashFlowStatus.shortfall => (
          FolioColors.crimson,
          Icons.error_outline_rounded,
          'Short by ${CurrencyFormatter.formatCompact(summary.shortfallAmount)}',
        ),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
