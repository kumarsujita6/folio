import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';

/// Quick actions row beneath the active hero card:
/// Urgency pill, Due amount/date, "Copy INR ", and morphing emerald "Mark Paid".
class CardActionBar extends StatelessWidget {
  const CardActionBar({
    super.key,
    required this.card,
    required this.onTogglePaid,
    required this.onOpenDetail,
  });

  final CreditCardEntry card;
  final VoidCallback onTogglePaid;
  final VoidCallback onOpenDetail;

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
              // Color-coded status pill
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
              // Copy INR  quick button
              OutlinedButton.icon(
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
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy \u20B9'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.folioTextPrimary,
                  side: BorderSide(color: context.folioBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Morphing emerald checkmark Mark Paid button
              Expanded(
                child: _MorphMarkPaidButton(
                  isPaid: card.isPaidThisCycle,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    onTogglePaid();
                  },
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
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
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
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: isPaid
                ? const Row(
                    key: ValueKey('paid'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 18, color: Colors.white),
                      SizedBox(width: 7),
                      Text(
                        'Paid \u00B7 Undo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  )
                : Row(
                    key: ValueKey('unpaid'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_rounded, size: 18, color: fgColor),
                      const SizedBox(width: 7),
                      Text(
                        'Mark Paid',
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
    );
  }
}
