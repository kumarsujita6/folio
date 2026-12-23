import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_glass.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../domain/billing_cycle_utils.dart';
import '../skins/card_skin.dart';
import '../skins/procedural_card_widget.dart';
import '../skins/tilt_card_wrapper.dart';
import 'hero_card_action_tray.dart';
import 'wallet_deck_controller.dart';

/// Focused hero wallet card with:
/// - **Stage A**: Angled entry reveal followed by [HeroCardActionTray] unfold.
/// - **Compact Deck Header**: `CARDS` label + frosted `All Cards (N)` glass pill.
/// - **Layered Edge Hint**: 2-3 peeking top-edge rims above the hero card.
/// - **Horizontal Swipe**: Smooth spring-animated card switching with
///   minimalist expanding pill dot indicator (`\u2022 \u2022 \u2501\u2501 \u2022 \u2022`) below the card.
/// - **Stage B**: Passive pull-down gesture to launch the full-screen cascade.
class FolioWalletDeck extends StatefulWidget {
  const FolioWalletDeck({
    super.key,
    required this.controller,
    required this.allCards,
    required this.cycleCards,
    required this.activeCard,
    required this.unbilledTotal,
    this.latestStatement,
    required this.scrollController,
    required this.onOpenCascade,
    required this.onSelectCard,
    required this.onOpenDetail,
    required this.onPayTap,
    required this.onTogglePaid,
    required this.onLogSpend,
    required this.onOpenUnbilled,
    this.onOpenStatement,
  });

  final WalletDeckController controller;
  final List<CreditCardEntry> allCards;
  final List<CreditCardEntry> cycleCards;
  final CreditCardEntry activeCard;
  final double unbilledTotal;
  final StatementEntry? latestStatement;
  final ScrollController scrollController;
  final VoidCallback onOpenCascade;
  final ValueChanged<int> onSelectCard;
  final ValueChanged<CreditCardEntry> onOpenDetail;
  final VoidCallback onPayTap;
  final VoidCallback onTogglePaid;
  final VoidCallback onLogSpend;
  final VoidCallback onOpenUnbilled;
  final VoidCallback? onOpenStatement;

  @override
  State<FolioWalletDeck> createState() => _FolioWalletDeckState();
}

class _FolioWalletDeckState extends State<FolioWalletDeck> {
  int? _activePointerId;
  Offset _startPos = Offset.zero;
  Offset _lastPos = Offset.zero;
  int _lastTimeMs = 0;
  double _velocityY = 0.0;
  bool _dragActive = false;
  bool _dragRejected = false;

  double _horizDragDx = 0.0;
  int _swipeDirection = 1;

  void _onPointerDown(PointerDownEvent event) {
    if (widget.controller.isOverlayVisible) return;
    _activePointerId = event.pointer;
    _startPos = event.position;
    _lastPos = event.position;
    _lastTimeMs = event.timeStamp.inMilliseconds;
    _velocityY = 0.0;
    _dragActive = false;
    _dragRejected = false;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointerId) return;
    if (widget.controller.isOverlayVisible) return;

    final dx = event.position.dx - _startPos.dx;
    final dy = event.position.dy - _startPos.dy;
    final nowMs = event.timeStamp.inMilliseconds;
    final dtMs = nowMs - _lastTimeMs;
    if (dtMs > 0) {
      final instVy = ((event.position.dy - _lastPos.dy) / dtMs) * 1000.0;
      _velocityY = (_velocityY * 0.4) + (instVy * 0.6);
    }
    _lastPos = event.position;
    _lastTimeMs = nowMs;

    if (!_dragActive && !_dragRejected) {
      final atTop = !widget.scrollController.hasClients ||
          widget.scrollController.offset <= 1.0;

      if (dy < -6.0 || !atTop || dx.abs() > 10.0) {
        _dragRejected = true;
        return;
      }

      if (atTop && dy > 8.0 && dy > dx.abs() * 1.15) {
        _dragActive = true;
        widget.controller.startDrag();
        widget.controller.updateDrag(dy);
      }
      return;
    }

    if (_dragActive) {
      widget.controller.updateDrag(math.max(0.0, dy));
    }
  }

  void _onPointerEnd(PointerEvent event) {
    if (event.pointer != _activePointerId) return;
    final wasActive = _dragActive;
    final vy = _velocityY;
    _activePointerId = null;
    _dragActive = false;
    _dragRejected = false;
    _velocityY = 0.0;

    if (wasActive) {
      widget.controller.endDrag(
        vy,
        disableAnimations: MediaQuery.disableAnimationsOf(context),
      );
    }
  }

  void _cycleTo(int nextIdx, int currentIdx) {
    if (nextIdx == currentIdx) return;
    _swipeDirection = nextIdx > currentIdx ? 1 : -1;
    // Handle wrap-around cleanly.
    final len = widget.cycleCards.length;
    if (currentIdx == len - 1 && nextIdx == 0) _swipeDirection = 1;
    if (currentIdx == 0 && nextIdx == len - 1) _swipeDirection = -1;
    HapticFeedback.selectionClick();
    widget.onSelectCard(widget.cycleCards[nextIdx].id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final isEntry = ctrl.phase == WalletDeckPhase.entryReveal;
        final easedEntry =
            isEntry ? Curves.easeOutCubic.transform(ctrl.entryProgress) : 1.0;

        final entryDy = isEntry ? 140.0 * (1.0 - easedEntry) : 0.0;
        final entryRotZ = isEntry ? -0.38 * (1.0 - easedEntry) : 0.0;
        final entryScale = isEntry ? (0.88 + 0.12 * easedEntry) : 1.0;

        final pullDy =
            ctrl.isOverlayVisible ? 0.0 : (ctrl.dragProgress * 108.0);
        final rimFade = isEntry
            ? (easedEntry * 1.0).clamp(0.0, 1.0)
            : (1.0 - (ctrl.dragProgress / 0.35)).clamp(0.0, 1.0);
        final cardHiddenBehindOverlay = ctrl.isOverlayVisible;

        final others = widget.allCards
            .where((c) => c.id != widget.activeCard.id)
            .take(3)
            .toList();

        final activeIdx = widget.cycleCards
            .indexWhere((c) => c.id == widget.activeCard.id);
        final safeIdx = activeIdx >= 0 ? activeIdx : 0;
        final disableAnim = MediaQuery.disableAnimationsOf(context);
        final swapDur = disableAnim
            ? Duration.zero
            : const Duration(milliseconds: 300);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact stack trigger header bar above peeking edges
            if (widget.allCards.length >= 2)
              Opacity(
                opacity: rimFade,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'CARDS',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: context.folioTextMuted,
                                    letterSpacing: 1.15,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FolioGlassPill(
                        blur: false,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        onTap: widget.onOpenCascade,
                        child: Row(
                          key: const ValueKey('all_cards_stack_btn'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'All Cards (${widget.allCards.length})',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: context.folioTextPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.1,
                              ).tabular,
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              LucideIcons.chevronDown,
                              size: 13,
                              color: context.folioTextSecondary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Layered top-edge rim hint + Hero card with horizontal swap & pull-down
            Opacity(
              opacity: cardHiddenBehindOverlay ? 0.0 : 1.0,
              child: Transform.translate(
                offset: Offset(0, entryDy + pullDy),
                child: Transform.rotate(
                  angle: entryRotZ,
                  alignment: Alignment.center,
                  child: Transform.scale(
                    scale: entryScale,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (others.isNotEmpty)
                          Opacity(
                            opacity: rimFade,
                            child: GestureDetector(
                              key: const ValueKey('stack_peek_trigger'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onOpenCascade();
                              },
                              child: _TopEdgeRimPeek(peekCards: others),
                            ),
                          ),
                        Listener(
                          behavior: HitTestBehavior.translucent,
                          onPointerDown: _onPointerDown,
                          onPointerMove: _onPointerMove,
                          onPointerUp: _onPointerEnd,
                          onPointerCancel: _onPointerEnd,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              if (_dragActive ||
                                  ctrl.isDragging ||
                                  ctrl.isOverlayVisible) {
                                return;
                              }
                              HapticFeedback.lightImpact();
                              widget.onOpenDetail(widget.activeCard);
                            },
                            onHorizontalDragStart: (_) {
                              _horizDragDx = 0.0;
                            },
                            onHorizontalDragUpdate: (details) {
                              if (widget.cycleCards.length < 2 ||
                                  _dragActive ||
                                  ctrl.isDragging) {
                                return;
                              }
                              setState(() {
                                _horizDragDx =
                                    (_horizDragDx + details.delta.dx)
                                        .clamp(-84.0, 84.0);
                              });
                            },
                            onHorizontalDragCancel: () {
                              if (_horizDragDx != 0) {
                                setState(() => _horizDragDx = 0.0);
                              }
                            },
                            onHorizontalDragEnd: (details) {
                              final dx = _horizDragDx;
                              setState(() => _horizDragDx = 0.0);
                              if (widget.cycleCards.length < 2 ||
                                  _dragActive ||
                                  ctrl.isDragging) {
                                return;
                              }
                              final vx = details.primaryVelocity ?? 0;
                              final len = widget.cycleCards.length;
                              if (vx < -220 || dx < -48) {
                                _cycleTo((safeIdx + 1) % len, safeIdx);
                              } else if (vx > 220 || dx > 48) {
                                _cycleTo((safeIdx - 1 + len) % len, safeIdx);
                              }
                            },
                            child: Transform.translate(
                              offset: Offset(_horizDragDx * 0.35, 0),
                              child: AnimatedSwitcher(
                                duration: swapDur,
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  if (disableAnim) return child;
                                  final isIncoming = child.key ==
                                      ValueKey(widget.activeCard.id);
                                  final offsetX = isIncoming
                                      ? _swipeDirection * 0.14
                                      : -_swipeDirection * 0.14;
                                  final slide = Tween<Offset>(
                                    begin: Offset(offsetX, 0),
                                    end: Offset.zero,
                                  ).animate(animation);
                                  final scale = Tween<double>(
                                    begin: 0.94,
                                    end: 1.0,
                                  ).animate(animation);
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: slide,
                                      child: ScaleTransition(
                                        scale: scale,
                                        child: child,
                                      ),
                                    ),
                                  );
                                },
                                child: TiltCardWrapper(
                                  key: ValueKey(widget.activeCard.id),
                                  triggerShimmer: true,
                                  builder: (context, tiltX, tiltY) {
                                    final badge = _badgeFor(widget.activeCard);
                                    return Hero(
                                      tag: 'credit_card_${widget.activeCard.id}',
                                      child: Material(
                                        type: MaterialType.transparency,
                                        child: ProceduralCardWidget(
                                          skinId: widget.activeCard.skinId,
                                          headerTitle:
                                              widget.activeCard.bankName,
                                          subtitle: widget.activeCard.cardName,
                                          last4: widget.activeCard.last4,
                                          network: widget.activeCard.network,
                                          badgeText: badge.label,
                                          badgeColor: badge.color,
                                          tiltX: tiltX,
                                          tiltY: tiltY,
                                          cornerRadius: FolioRadius.card,
                                        ),
                                      ),
                                    );
                                  },
                                ),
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

            // Minimalist expanding pill dot indicator directly beneath hero card
            if (widget.cycleCards.length >= 2)
              Opacity(
                opacity: cardHiddenBehindOverlay ? 0.0 : rimFade,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _ExpandingCardDots(
                    count: widget.cycleCards.length,
                    activeIndex: safeIdx,
                    activeColor: CardSkins.byId(widget.activeCard.skinId)
                        .accentColor,
                    onDotTap: (i) => _cycleTo(i, safeIdx),
                  ),
                ),
              ),

            // Unified Attached Action Module tucked behind hero card during cascade
            Opacity(
              opacity: cardHiddenBehindOverlay ? 0.0 : 1.0,
              child: Transform.translate(
                offset: Offset(0, entryDy + pullDy),
                child: HeroCardActionTray(
                  card: widget.activeCard,
                  collapseFraction: ctrl.trayCollapse,
                  unbilledTotal: widget.unbilledTotal,
                  latestStatement: widget.latestStatement,
                  onPayTap: widget.onPayTap,
                  onTogglePaid: widget.onTogglePaid,
                  onOpenDetail: () => widget.onOpenDetail(widget.activeCard),
                  onLogSpend: widget.onLogSpend,
                  onOpenUnbilled: widget.onOpenUnbilled,
                  onOpenStatement: widget.onOpenStatement,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  ({String? label, Color? color}) _badgeFor(CreditCardEntry card) {
    final status = BillingCycleUtils.resolveCardCycle(
      card,
      latestStatement: widget.latestStatement,
    );
    if (status.isPaid) {
      return (label: 'PAID', color: FolioColors.emerald);
    }
    if (status.urgency == DueUrgency.critical) {
      return (
        label: status.badgeLabel ?? 'DUE TODAY',
        color: FolioColors.crimson,
      );
    }
    if (status.urgency == DueUrgency.warning) {
      return (label: status.badgeLabel, color: FolioColors.amber);
    }
    return (label: null, color: null);
  }
}

class _ExpandingCardDots extends StatelessWidget {
  const _ExpandingCardDots({
    required this.count,
    required this.activeIndex,
    required this.activeColor,
    required this.onDotTap,
  });

  final int count;
  final int activeIndex;
  final Color activeColor;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final dur = FolioMotion.durationOf(context, FolioMotion.standard);
    final curve = FolioMotion.curveOf(context, Curves.easeOutBack);
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: 0.16);
    final dotActive = isDark ? Color.lerp(Colors.white, activeColor, 0.35)! : const Color(0xFF111115);

    return SizedBox(
      height: 12,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < count; i++)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onDotTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3.5,
                      vertical: 3.0,
                    ),
                    child: AnimatedContainer(
                      duration: dur,
                      curve: curve,
                      width: i == activeIndex ? 20.0 : 5.0,
                      height: 5.0,
                      decoration: BoxDecoration(
                        color: i == activeIndex ? dotActive : inactiveColor,
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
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

/// Subtle 2-to-3-card layered top-edge rim peeking above the hero card,
/// tinted with the real next-card procedural skins.
class _TopEdgeRimPeek extends StatelessWidget {
  const _TopEdgeRimPeek({required this.peekCards});

  final List<CreditCardEntry> peekCards;

  @override
  Widget build(BuildContext context) {
    final visible = peekCards.take(3).toList();
    const stepH = 5.0;
    final totalH = (visible.length * stepH) + 3.0;

    return SizedBox(
      height: totalH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = visible.length - 1; i >= 0; i--)
            Builder(
              builder: (context) {
                final skin = CardSkins.byId(visible[i].skinId);
                final inset = (i + 1) * 14.0;
                final top = (visible.length - 1 - i) * stepH;
                return Positioned(
                  left: inset,
                  right: inset,
                  top: top,
                  bottom: -10,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                        gradient: LinearGradient(
                          colors: skin.gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.topRight,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                          width: 0.7,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
