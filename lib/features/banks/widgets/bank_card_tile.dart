import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_tokens.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../cards/skins/card_skin.dart';
import '../../cards/skins/procedural_card_painter.dart';
import '../domain/bank_balance_engine.dart';

class BankCardTile extends StatelessWidget {
  const BankCardTile({
    super.key,
    required this.account,
    required this.onTap,
    required this.onQuickUpdateBalance,
  });

  final BankAccountEntry account;
  final VoidCallback onTap;
  final VoidCallback onQuickUpdateBalance;

  @override
  Widget build(BuildContext context) {
    final skin = CardSkins.byId(account.skinId);
    return FolioPressScale(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Hero(
          tag: 'bank_card_${account.id}',
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              margin: const EdgeInsets.only(bottom: FolioSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(FolioRadius.card),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: CustomPaint(
                painter: ProceduralCardPainter(
                  skin: skin,
                  cornerRadius: FolioRadius.card,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(FolioSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${account.bankName.toUpperCase()} \u00B7 ${account.accountType.toUpperCase()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: skin.subtleTextColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: FolioTypography.trackingPx(
                                      10.5,
                                      FolioTypography.microLabelTrackingEm,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: FolioSpacing.xxs),
                                Text(
                                  account.accountNickname,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: skin.textColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\u2022\u2022 ${account.last4}',
                            style: TextStyle(
                              color: skin.textColor.withValues(alpha: 0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.4,
                            ).tabular,
                          ),
                        ],
                      ),
                      const SizedBox(height: FolioSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CURRENT BALANCE',
                                  style: TextStyle(
                                    color: skin.subtleTextColor
                                        .withValues(alpha: 0.8),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: FolioTypography.trackingPx(
                                      10,
                                      FolioTypography.microLabelTrackingEm,
                                    ),
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatInr(
                                    account.currentBalance,
                                  ),
                                  style: TextStyle(
                                    color: skin.textColor,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: FolioTypography.trackingPx(
                                      24,
                                      -0.02,
                                    ),
                                  ).tabular,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Updated ${BankBalanceEngine.relativeTime(account.balanceUpdatedAt)} \u00B7 ${BankBalanceEngine.sourceBadge(account.lastBalanceSource)}',
                                  style: TextStyle(
                                    color: skin.subtleTextColor
                                        .withValues(alpha: 0.8),
                                    fontSize: 11,
                                  ).tabular,
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              onQuickUpdateBalance();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: FolioSpacing.sm,
                                vertical: FolioSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius:
                                    BorderRadius.circular(FolioRadius.pill),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  width: FolioBorders.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.pencil,
                                    size: 13,
                                    color: skin.textColor,
                                  ),
                                  const SizedBox(width: FolioSpacing.xxs),
                                  Text(
                                    'Update',
                                    style: TextStyle(
                                      color: skin.textColor,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
