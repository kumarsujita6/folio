import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_tokens.dart';
import '../../../data/db/app_database.dart';
import '../widgets/card_action_bar.dart';

/// Unified attached action drawer sitting directly beneath the hero card's
/// pagination dot indicator. Slides smoothly upward and tucks completely
/// behind the hero card as [collapseFraction] progresses `0.0 -> 1.0`.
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
  final double collapseFraction;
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

    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: heightFactor,
        child: Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, -16.0 * t),
            child: Padding(
              padding: const EdgeInsets.only(top: FolioSpacing.sm),
              child: CardActionBar(
                card: card,
                latestStatement: latestStatement,
                unbilledTotal: unbilledTotal,
                onPayTap: onPayTap,
                onTogglePaid: onTogglePaid,
                onOpenDetail: onOpenDetail,
                onLogSpend: onLogSpend,
                onOpenUnbilled: onOpenUnbilled,
                onOpenStatement: onOpenStatement,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
