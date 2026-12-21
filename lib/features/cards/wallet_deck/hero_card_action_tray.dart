import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../statements/parser/statement_text_utils.dart';
import '../domain/billing_cycle_utils.dart';
import '../widgets/card_action_bar.dart';

/// Sleek attached action drawer sitting directly beneath the hero card.
/// Houses Statement-ready pill, Unbilled / + Log strip, and [CardActionBar]
/// (`Copy \u20B9`, `Pay` / UPI Quick-Pay, `Mark Paid`, `Details`).
///
/// Slides smoothly upward and tucks completely *behind* the hero card's bottom
/// edge as [collapseFraction] progresses `0.0 -> 1.0`.
class HeroCardActionTray extends StatelessWidget {
  const HeroCardActionTray({
    super.key,
    required this.card,
    required this.collapseFraction,
    required this.unbilledTotal,
    this.latestStatement,
    required this.onPayTap,
    required this.onTogglePaid,
    required this.onOpenDetail,
    required this.onLogSpend,
    required this.onOpenUnbilled,
    this.onOpenStatement,
  });

  final CreditCardEntry card;
  final double collapseFraction; // 0.0 visible, 1.0 tucked completely behind card
  final double unbilledTotal;
  final StatementEntry? latestStatement;
  final VoidCallback onPayTap;
  final VoidCallback onTogglePaid;
  final VoidCallback onOpenDetail;
  final VoidCallback onLogSpend;
  final VoidCallback onOpenUnbilled;
  final VoidCallback? onOpenStatement;

  @override
  Widget build(BuildContext context) {
    final t = collapseFraction.clamp(0.0, 1.0);
    if (t >= 0.999) return const SizedBox.shrink();

    final heightFactor = (1.0 - t).clamp(0.0, 1.0);
    final opacity = (1.0 - t * 1.35).clamp(0.0, 1.0);
    final cycle = BillingCycleUtils.compute(
      statementDay: card.statementDay,
      dueDay: card.dueDay,
    );

    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: heightFactor,
        child: Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, -18.0 * t),
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (latestStatement != null && onOpenStatement != null) ...[
                    _StatementPillMini(
                      statement: latestStatement!,
                      onTap: onOpenStatement!,
                    ),
                    const SizedBox(height: 8),
                  ],
                  // Compact Unbilled / + Log strip
                  Container(
                    padding: const EdgeInsets.fromLTRB(13, 8, 8, 8),
                    decoration: BoxDecoration(
                      color: context.folioSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.folioBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: onOpenUnbilled,
                            borderRadius: BorderRadius.circular(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'UNBILLED \u00B7 ${CurrencyFormatter.formatInr(unbilledTotal)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: context.folioTextPrimary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                Text(
                                  'Next bill in ${cycle.daysUntilNextStatement} day${cycle.daysUntilNextStatement == 1 ? '' : 's'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: context.folioTextMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            onLogSpend();
                          },
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Log'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  CardActionBar(
                    card: card,
                    onPayTap: onPayTap,
                    onTogglePaid: onTogglePaid,
                    onOpenDetail: onOpenDetail,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatementPillMini extends StatelessWidget {
  const _StatementPillMini({
    required this.statement,
    required this.onTap,
  });

  final StatementEntry statement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final month =
        StatementTextUtils.monthNameFromBillingMonth(statement.billingMonth);
    final hasFees = statement.totalFees > 0;
    final accent = hasFees ? FolioColors.amber : FolioColors.emerald;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(
                hasFees
                    ? Icons.warning_amber_rounded
                    : Icons.auto_awesome_rounded,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hasFees
                      ? '$month statement ready \u00B7 fees detected'
                      : '$month statement ready',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
