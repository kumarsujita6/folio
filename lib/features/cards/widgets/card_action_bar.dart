import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';

/// Quick actions row beneath the active hero card:
/// Urgency pill, Due amount/date, "Copy \u20B9", smart "Pay" (UPI Quick-Pay),
/// and morphing emerald checkmark "Mark Paid" with celebratory ring-burst.
class CardActionBar extends StatelessWidget {
  const CardActionBar({
    super.key,
    required this.card,
    required this.onTogglePaid,
    required this.onOpenDetail,
    this.onPayTap,
  });

  final CreditCardEntry card;
  final VoidCallback onTogglePaid;
  final VoidCallback onOpenDetail;
  final VoidCallback? onPayTap;

  @override
  Widget build(BuildContext context) {
    final remaining = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    final isEffectivelyPaid = card.isPaidThisCycle || remaining <= 0;
    final dueDate = DueDateUtils.nextDueDate(card.dueDay);
    final urgency = DueDateUtils.urgencyFor(
      dueDay: card.dueDay,
      isPaid: isEffectivelyPaid,
    );
    final statusLabel = DueDateUtils.cardStatusLabel(
      dueDay: card.dueDay,
      isPaid: isEffectivelyPaid,
      remainingDue: remaining,
    );

    final urgencyColor = switch (urgency) {
      DueUrgency.paid => FolioColors.emerald,
      DueUrgency.critical => FolioColors.crimson,
      DueUrgency.warning => FolioColors.amber,
      DueUrgency.normal => context.folioTextSecondary,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                    decoration: BoxDecoration(
                      color: urgencyColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: urgencyColor.withValues(alpha: 0.35),
                        width: 0.9,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: urgencyColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: urgencyColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onOpenDetail();
                },
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Details',
                      style: TextStyle(
                        color: context.folioTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: context.folioTextSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEffectivelyPaid ? 'STATEMENT TOTAL' : 'REMAINING DUE',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatInr(
                          isEffectivelyPaid ? card.totalDue : remaining,
                        ),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: isEffectivelyPaid
                              ? FolioColors.emerald
                              : context.folioTextPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'DUE DATE',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DueDateUtils.formatShort(dueDate),
                    style: TextStyle(
                      color: context.folioTextPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (card.minDue > 0 && !isEffectivelyPaid)
                    Text(
                      'Min ${CurrencyFormatter.formatInr(card.minDue)}',
                      style: TextStyle(
                        color: context.folioTextMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Compact Copy \u20B9 icon button
              IconButton.outlined(
                tooltip: 'Copy \u20B9',
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  final copyVal = CurrencyFormatter.formatForClipboard(
                    isEffectivelyPaid ? card.totalDue : remaining,
                  );
                  await Clipboard.setData(ClipboardData(text: copyVal));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Copied \u20B9$copyVal for ${card.bankName} \u2022\u2022 ${card.last4}',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                style: IconButton.styleFrom(
                  side: BorderSide(color: context.folioBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  minimumSize: const Size(44, 44),
                ),
                icon: const Icon(Icons.copy_rounded, size: 17),
              ),
              if (!isEffectivelyPaid && onPayTap != null) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onPayTap!();
                  },
                  icon: const Icon(Icons.bolt_rounded, size: 16),
                  label: const Text('Pay'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.folioAccent,
                    side: BorderSide(
                      color: context.folioAccent.withValues(alpha: 0.55),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              // Morphing emerald checkmark Mark Paid button with burst effect
              Expanded(
                child: FolioPaidBurstOverlay(
                  triggerKey: card.isPaidThisCycle,
                  child: _MorphMarkPaidButton(
                    isPaid: card.isPaidThisCycle,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      onTogglePaid();
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MorphMarkPaidButton extends StatelessWidget {
  const _MorphMarkPaidButton({
    required this.isPaid,
    required this.onTap,
  });

  final bool isPaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isPaid
        ? FolioColors.emerald
        : (context.isDark
            ? FolioColors.darkTextPrimary
            : const Color(0xFF111318));
    final fgColor = isPaid
        ? Colors.white
        : (context.isDark ? Colors.black : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: FolioMotion.durationOf(context, const Duration(milliseconds: 280)),
        curve: FolioMotion.curveOf(context, Curves.easeOutBack),
        height: 44,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isPaid
              ? [
                  BoxShadow(
                    color: FolioColors.emerald.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AnimatedSwitcher(
              duration: FolioMotion.durationOf(
                context,
                const Duration(milliseconds: 240),
              ),
              switchInCurve: FolioMotion.curveOf(context, Curves.easeOutBack),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: isPaid
                  ? const FittedBox(
                      key: ValueKey('paid'),
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 18, color: Colors.white),
                          SizedBox(width: 7),
                          Text(
                            'Paid \u00B7 Undo',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )
                  : FittedBox(
                      key: ValueKey('unpaid'),
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded, size: 18, color: fgColor),
                          const SizedBox(width: 7),
                          Text(
                            'Mark Paid',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: fgColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
