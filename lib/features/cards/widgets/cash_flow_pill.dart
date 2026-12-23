import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/cash_flow_utils.dart';
import '../../../core/utils/currency_formatter.dart';

/// Refined Cash-Flow Check glass pill comparing total Bank balances against
/// Remaining Monthly Dues (Cards + EMIs).
class CashFlowPill extends StatelessWidget {
  const CashFlowPill({
    super.key,
    required this.summary,
    this.onTap,
    this.compact = false,
  });

  final CashFlowSummary summary;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = switch (summary.status) {
      CashFlowStatus.covered when summary.totalRemainingDue <= 0 => (
          context.folioSuccess,
          LucideIcons.badgeCheck,
          compact
              ? 'Covered \u00B7 ${CurrencyFormatter.formatCompact(summary.totalBankBalance)}'
              : 'All dues cleared \u00B7 ${CurrencyFormatter.formatCompact(summary.totalBankBalance)} liquid',
        ),
      CashFlowStatus.covered => (
          context.folioSuccess,
          LucideIcons.circleCheck,
          compact
              ? 'Covered \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)}'
              : 'Covered \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)} buffer',
        ),
      CashFlowStatus.tight => (
          context.folioWarning,
          LucideIcons.triangleAlert,
          compact
              ? 'Tight \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)}'
              : 'Tight buffer \u00B7 +${CurrencyFormatter.formatCompact(summary.netAfterDues)} left',
        ),
      CashFlowStatus.shortfall => (
          context.folioError,
          LucideIcons.circleAlert,
          compact
              ? 'Short ${CurrencyFormatter.formatCompact(summary.shortfallAmount)}'
              : 'Short by ${CurrencyFormatter.formatCompact(summary.shortfallAmount)}',
        ),
    };

    return FolioBubbleTap(
      enabled: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(FolioRadius.pill),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? FolioSpacing.xs + 2 : FolioSpacing.sm,
              vertical: compact ? 4 : FolioSpacing.xs - 1,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: context.isDark ? 0.13 : 0.10),
              borderRadius: BorderRadius.circular(FolioRadius.pill),
              border: Border.all(
                color: color.withValues(alpha: context.isDark ? 0.28 : 0.22),
                width: FolioBorders.hairline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: compact ? 12.5 : 14, color: color),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: compact ? 11 : 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.05,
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
