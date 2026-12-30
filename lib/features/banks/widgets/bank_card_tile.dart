import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_tokens.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../cards/skins/card_skin.dart';
import '../domain/bank_balance_engine.dart';

/// Architectural obsidian/porcelain bank account card with a subtle bank-accent
/// edge glow bar and corner radial tint, single-glance tabular balance, and
/// frosted `Update` stadium pill.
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
    final isDark = context.isDark;
    final accent = switch(account.bankName.trim().toLowerCase()) {
      'iob' || 'indian overseas bank' => const Color(0xFF2674BC),
      'ippb' || 'india post payments bank' => const Color(0xFFBD454D),
      'sbi' || 'state bank of india' => const Color(0xFF259ED8),
      'kotak' || 'kotak mahindra bank' => const Color(0xFF6E62BD),
      _ => CardSkins.byId(account.skinId).accentColor,
    };
    final initials = _monogram(account.bankName);

    return FolioBubbleTap(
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
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: context.folioSurface1,
                borderRadius: BorderRadius.circular(FolioRadius.card),
                border: Border.all(
                  color: context.folioBorder,
                  width: FolioBorders.hairline,
                ),
                boxShadow: context.folioCardShadow,
              ),
              child: Stack(
                children: [
                  // Whisper-soft corner radial bank tint
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(1.0, -1.0),
                            radius: 1.25,
                            colors: [
                              accent.withValues(alpha: isDark ? 0.11 : 0.07),
                              accent.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Subtle vertical left-edge accent bar
                  Positioned(
                    left: 0,
                    top: 18,
                    bottom: 18,
                    width: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.85 : 0.72),
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      FolioSpacing.lg,
                      FolioSpacing.md + 2,
                      FolioSpacing.md + 2,
                      FolioSpacing.md + 2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: accent.withValues(
                                  alpha: isDark ? 0.14 : 0.11,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: accent.withValues(
                                    alpha: isDark ? 0.28 : 0.22,
                                  ),
                                  width: FolioBorders.hairline,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: TextStyle(
                                    color: isDark
                                        ? Color.lerp(Colors.white, accent, 0.55)
                                        : context.folioTextPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: FolioSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    account.accountNickname,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: context.folioTextPrimary,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    [if(account.accountNickname!=account.bankName)account.bankName,
                                      if(account.accountType.toLowerCase()!='unknown')account.accountType,
                                      '\u2022\u2022 ${account.last4}'].join(' \u00B7 '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: context.folioTextMuted,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                    ).tabular,
                                  ),
                                ],
                              ),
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
                                    CurrencyFormatter.formatInr(
                                      account.currentBalance,
                                    ),
                                    style: TextStyle(
                                      color: context.folioTextPrimary,
                                      fontSize: 25,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.8,
                                      height: 1.08,
                                    ).tabular,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Updated ${BankBalanceEngine.relativeTime(account.balanceUpdatedAt)} \u00B7 ${BankBalanceEngine.sourceBadge(account.lastBalanceSource)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: context.folioTextMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ).tabular,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: FolioSpacing.xs),
                            FolioBubbleTap(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    onQuickUpdateBalance();
                                  },
                                  borderRadius:
                                      BorderRadius.circular(FolioRadius.pill),
                                  child: Ink(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? FolioSurfaces.darkGlass
                                          : FolioSurfaces.lightSurface2,
                                      borderRadius: BorderRadius.circular(
                                        FolioRadius.pill,
                                      ),
                                      border: Border.all(
                                        color: context.folioGlassBorder,
                                        width: FolioBorders.hairline,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.pencil,
                                          size: 12.5,
                                          color: context.folioTextPrimary,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          'Update',
                                          style: TextStyle(
                                            color: context.folioTextPrimary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _monogram(String bankName) {
    final parts = bankName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'BK';
    if (parts.length == 1) {
      final s = parts.first.toUpperCase();
      return s.length >= 2 ? s.substring(0, 2) : s;
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
