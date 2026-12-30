import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../domain/billing_cycle_utils.dart';
import '../skins/procedural_card_widget.dart';
import 'wallet_deck_controller.dart';

/// Full-screen Samsung Wallet-style interactive vertical cascade stack overlay.
///
/// - **Stage C**: Background cards sweep diagonally from the right edge upward
///   into crisp vertical alignment behind the bottom-front active card.
/// - **Stage D**: Tapping any peeking card (or swiping up on the front card)
///   compresses the stack into a tight 3-4dp layered edge deck before tucking
///   the background edges away and focusing the newly chosen card.
class WalletCascadeOverlay extends StatefulWidget {
  const WalletCascadeOverlay({
    super.key,
    required this.controller,
    required this.cards,
    required this.activeCardId,
    required this.onSelectAndCollapse,
    required this.onClose,
    required this.onManageAddCard,
  });

  final WalletDeckController controller;
  final List<CreditCardEntry> cards;
  final int activeCardId;
  final ValueChanged<int> onSelectAndCollapse;
  final VoidCallback onClose;
  final VoidCallback onManageAddCard;

  @override
  State<WalletCascadeOverlay> createState() => _WalletCascadeOverlayState();
}

class _WalletCascadeOverlayState extends State<WalletCascadeOverlay> {
  double _frontSwipeDy = 0.0;
  bool _frontSwipeTriggered = false;

  WalletDeckController get controller => widget.controller;
  List<CreditCardEntry> get cards => widget.cards;
  int get activeCardId => widget.activeCardId;
  ValueChanged<int> get onSelectAndCollapse => widget.onSelectAndCollapse;
  VoidCallback get onClose => widget.onClose;
  VoidCallback get onManageAddCard => widget.onManageAddCard;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (!controller.isOverlayVisible && controller.backdropOpacity <= 0.0) {
          return const SizedBox.shrink();
        }
        if (cards.isEmpty) return const SizedBox.shrink();

        final isDark = context.isDark;
        final bgBase = isDark
            ? FolioSurfaces.darkScaffold
            : FolioSurfaces.lightScaffold;
        final backdropAlpha = controller.backdropOpacity.clamp(0.0, 1.0);
        final isCollapsing =
            controller.phase == WalletDeckPhase.collapsingToFocus;

        // Order cards so the active/collapsing-front card sits at index 0
        // (rendered last with highest z-index at the bottom of the stack).
        final frontId = isCollapsing && controller.collapsingFrontCardId != null
            ? controller.collapsingFrontCardId!
            : activeCardId;
        final frontIdx = cards.indexWhere((c) => c.id == frontId);
        final safeFrontIdx = frontIdx >= 0 ? frontIdx : 0;
        final orderedFrontFirst = <CreditCardEntry>[
          cards[safeFrontIdx],
          ...cards.sublist(safeFrontIdx + 1),
          ...cards.sublist(0, safeFrontIdx),
        ];

        return Positioned.fill(
          child: IgnorePointer(
            ignoring: !controller.isOverlayVisible,
            child: Material(
              color: bgBase.withValues(alpha: backdropAlpha),
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const hPad = 20.0;
                    const topHeaderH = 58.0;
                    const bottomFooterH = 56.0;
                    final screenW = constraints.maxWidth;
                    final cardW = math.max(120.0, screenW - hPad * 2);
                    final cardH = cardW / kCardAspectRatio;
                    final availH = math.max(
                      cardH + 80.0,
                      constraints.maxHeight - topHeaderH - bottomFooterH,
                    );

                    final bgCount = orderedFrontFirst.length - 1;
                    // Dynamic vertical peek per background card: clamp(64, 104)dp.
                    final rawStep = bgCount > 0
                        ? (availH - cardH - 20.0) / bgCount
                        : 64.0;
                    final peekStep = rawStep.clamp(64.0, 104.0);
                    final stackContentH = cardH + (bgCount * peekStep) + 16.0;
                    final needsScroll = stackContentH > availH;
                    final frontBaseTop = needsScroll
                        ? (bgCount * peekStep) + 8.0
                        : (availH - stackContentH) * .32 +
                              bgCount * peekStep +
                              8;

                    // Stage C / D fade for overlay header & footer.
                    final uiAlpha = isCollapsing
                        ? (1.0 - (controller.collapseProgress / 0.35)).clamp(
                            0.0,
                            1.0,
                          )
                        : controller.cascadeProgress.clamp(0.0, 1.0);

                    return Column(
                      children: [
                        // Minimalist top header: All Cards + count + frosted close button
                        Opacity(
                          opacity: uiAlpha,
                          child: SizedBox(
                            height: topHeaderH,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Folio Vault',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: context.folioTextPrimary,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.folioElevated,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: context.folioBorder,
                                      ),
                                    ),
                                    child: Text(
                                      '${cards.length}',
                                      style: TextStyle(
                                        color: context.folioTextSecondary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ).tabular,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    key: const ValueKey('cascade_close_btn'),
                                    tooltip: 'Close Stack',
                                    onPressed: onClose,
                                    style: IconButton.styleFrom(
                                      backgroundColor: context.folioGlass,
                                      side: BorderSide(
                                        color: context.folioGlassBorder,
                                      ),
                                      fixedSize: const Size(38, 38),
                                    ),
                                    icon: Icon(
                                      LucideIcons.x,
                                      size: 18,
                                      color: context.folioTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Interactive vertical cascade stack
                        Expanded(
                          child: SingleChildScrollView(
                            physics: needsScroll
                                ? const BouncingScrollPhysics()
                                : const NeverScrollableScrollPhysics(),
                            child: SizedBox(
                              width: screenW,
                              height: math.max(availH, stackContentH),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Render back-to-front so depth 0 (active front card) has highest z-index.
                                  for (
                                    int depth = orderedFrontFirst.length - 1;
                                    depth >= 0;
                                    depth--
                                  )
                                    _buildCascadeCard(
                                      context: context,
                                      card: orderedFrontFirst[depth],
                                      depth: depth,
                                      totalCards: orderedFrontFirst.length,
                                      screenW: screenW,
                                      hPad: hPad,
                                      frontBaseTop: frontBaseTop,
                                      peekStep: peekStep,
                                      isCollapsing: isCollapsing,
                                      isDark: isDark,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Bottom-right minimalist Manage / Add Card > cue
                        Opacity(
                          opacity: uiAlpha,
                          child: SizedBox(
                            height: bottomFooterH,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Swipe up or tap any card',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: context.folioTextMuted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: onManageAddCard,
                                    icon: const Icon(
                                      LucideIcons.creditCardPlus,
                                      size: 16,
                                    ),
                                    label: const Text('Add Card'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: context.folioTextPrimary,
                                      backgroundColor: context.folioGlass,
                                      side: BorderSide(
                                        color: context.folioGlassBorder,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          FolioRadius.pill,
                                        ),
                                      ),
                                      textStyle: const TextStyle(
                                        fontFamily: FolioTypography.fontFamily,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCascadeCard({
    required BuildContext context,
    required CreditCardEntry card,
    required int depth,
    required int totalCards,
    required double screenW,
    required double hPad,
    required double frontBaseTop,
    required double peekStep,
    required bool isCollapsing,
    required bool isDark,
  }) {
    final targetTop = frontBaseTop - (depth * peekStep);
    double dx = 0.0;
    double top = targetTop;
    double scale = 1.0;
    double opacity = 1.0;
    double shade = 0.0;

    if (!isCollapsing) {
      // Stage C: Staggered right-to-left diagonal cascade fan-out.
      final p = controller.cascadeProgress;
      if (depth > 0) {
        final maxDelay = math.min(0.45, (totalCards - 1) * 0.06);
        final start = ((depth * 28.0) / 460.0).clamp(0.0, maxDelay);
        final localT = ((p - start) / (1.0 - start)).clamp(0.0, 1.0);
        final eased = Curves.easeOutQuart.transform(localT);

        final startDx = math.min(screenW * 0.65, 260.0);
        final startTop = frontBaseTop - (24.0 * depth);

        dx = startDx * (1.0 - eased);
        top = startTop + (targetTop - startTop) * eased;
        scale = 0.94 + (0.06 * eased);
      } else {
        // Front card rests cleanly at bottom-front anchor.
        final eased = Curves.easeOutCubic.transform(p);
        top = frontBaseTop - (16.0 * (1.0 - eased));
      }
    } else {
      // Stage D: Phase 1 tight deck compression (0.0 -> 0.55)
      //          Phase 2 razor edge tuck & hero spring (0.55 -> 1.0)
      final cp = controller.collapseProgress;
      final phase1 = (cp / 0.55).clamp(0.0, 1.0);
      final eased1 = Curves.easeOutCubic.transform(phase1);
      final phase2 = ((cp - 0.55) / 0.45).clamp(0.0, 1.0);
      final eased2 = Curves.easeInOutCubic.transform(phase2);

      // Move whole deck smoothly upward toward hero anchor during phase 2.
      final heroAnchorOffset = -math.min(frontBaseTop * 0.55, 210.0) * eased2;

      if (depth == 0) {
        top = frontBaseTop + heroAnchorOffset;
        scale = 1.0;
      } else {
        final visibleEdge = depth <= 4;
        final compressedTop = frontBaseTop - (depth * 3.5);
        top =
            targetTop + (compressedTop - targetTop) * eased1 + heroAnchorOffset;
        scale = 1.0 - (0.02 * depth * eased1);
        shade = (depth * 0.08 * eased1).clamp(0.0, 0.34);

        if (!visibleEdge) {
          opacity = (1.0 - eased1).clamp(0.0, 1.0);
        } else {
          // Tuck the 3-4dp layered edge completely behind the front card in Phase 2.
          top += (depth * 3.5) * eased2;
          opacity = (1.0 - eased2).clamp(0.0, 1.0);
        }
      }
    }

    final status = BillingCycleUtils.resolveCardCycle(card);
    final rem=status.remainingDue;
    final isPaid=status.isPaid;
    final badge = _badgeFor(card,isPaid,rem);
    final amountStr = card.totalDue<=0 ? (card.billSource=='none'?'NO BILL':'ZERO DUE') :
        isPaid?'PAID':CurrencyFormatter.formatInr(rem);

    return Positioned(
      key: ValueKey('cascade_card_${card.id}'),
      top: top,
      left: hPad,
      right: hPad,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.topCenter,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectAndCollapse(card.id);
              },
              onVerticalDragStart: depth == 0
                  ? (_) {
                      _frontSwipeDy = 0.0;
                      _frontSwipeTriggered = false;
                    }
                  : null,
              onVerticalDragUpdate: depth == 0
                  ? (details) {
                      if (_frontSwipeTriggered) return;
                      _frontSwipeDy += details.delta.dy;
                      if (_frontSwipeDy < -60) {
                        _frontSwipeTriggered = true;
                        HapticFeedback.selectionClick();
                        onClose();
                      }
                    }
                  : null,
              onVerticalDragEnd: depth == 0
                  ? (details) {
                      if (_frontSwipeTriggered) return;
                      final vy = details.primaryVelocity ?? 0;
                      if (vy < -280 || _frontSwipeDy < -60) {
                        _frontSwipeTriggered = true;
                        HapticFeedback.selectionClick();
                        onClose();
                      }
                      _frontSwipeDy = 0.0;
                    }
                  : null,
              child: Stack(
                children: [
                  ProceduralCardWidget(
                    skinId: card.skinId,
                    headerTitle: card.bankName,
                    subtitle: card.cardName,
                    last4: card.last4,
                    network: card.network,
                    peekHeaderRight: amountStr,
                    badgeText: isPaid ? null : badge.label,
                    badgeColor: badge.color,
                    showTopScrim: true,
                    cornerRadius: 20,
                  ),
                  if (shade > 0)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: ColoredBox(
                            color: (isDark ? Colors.black : Colors.black54)
                                .withValues(alpha: shade),
                          ),
                        ),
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

  ({String? label, Color? color}) _badgeFor(
    CreditCardEntry card,
    bool isPaid,
    double rem,
  ) {
    final status = BillingCycleUtils.resolveCardCycle(card);
    if (status.isPaid) return (label: 'PAID', color: FolioColors.emerald);
    if (status.isOverdue) {
      return (label: 'OVERDUE', color: FolioColors.crimson);
    }
    if (status.urgency == DueUrgency.critical) {
      return (
        label: status.daysUntilDue == 0 ? 'TODAY' : '${status.daysUntilDue}D',
        color: FolioColors.crimson,
      );
    }
    if (status.urgency == DueUrgency.warning) {
      return (label: '${status.daysUntilDue}D', color: FolioColors.amber);
    }
    return (label: null, color: null);
  }
}
