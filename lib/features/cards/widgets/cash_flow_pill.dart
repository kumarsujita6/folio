import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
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
          context.folioSuccess,
          LucideIcons.badgeCheck,
          'All dues cleared \u00B7 ${CurrencyFormatter.formatCompact(summary.totalBankBalance)} liquid',
        ),
      CashFlowStatus.covered => (
          context.folioSuccess,
          LucideIcons.circleCheck,
          'Covered \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)} buffer',
        ),
      CashFlowStatus.tight => (
          context.folioWarning,
          LucideIcons.triangleAlert,
          'Tight buffer \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)} left',
        ),
      CashFlowStatus.shortfall => (
          context.folioError,
          LucideIcons.circleAlert,
          'Short by ${CurrencyFormatter.formatCompact(summary.shortfallAmount)}',
        ),
    };

    return FolioPressScale(
      enabled: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(FolioRadius.pill),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: FolioSpacing.sm,
              vertical: FolioSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(FolioRadius.pill),
              border: Border.all(
                color: color.withValues(alpha: 0.30),
                width: FolioBorders.hairline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: FolioSpacing.xs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ).tabular,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
