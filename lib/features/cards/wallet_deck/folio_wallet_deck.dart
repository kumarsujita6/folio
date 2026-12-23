import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../skins/card_skin.dart';
import '../skins/procedural_card_widget.dart';
import '../skins/tilt_card_wrapper.dart';
import 'hero_card_action_tray.dart';
import 'wallet_deck_controller.dart';

/// Focused hero wallet card with:
/// - **Stage A**: Angled entry reveal (`+140dp -> 0`, `-0.38 rad -> 0`, `0.88 -> 1.0`)
///   followed by smooth [HeroCardActionTray] unfold.
/// - **Subtle Layered Edge Hint**: 2-3 peeking top-edge rims above the hero card
///   tinted with the actual next-card skins when `allCards.length >= 2`, plus
///   a crisp 1-tap `All Cards (N) \u25BE` stack pill.
/// - **Stage B**: Zero-scroll-conflict passive pull-down tracker that ONLY
///   engages when `scrollController.offset <= 1.0` and drag is clearly downward.
///   Any upward drag passes straight through to the parent `ListView`.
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

  /// All cards in the wallet (used for layered top-edge skin hints & count).
  final List<CreditCardEntry> allCards;

  /// Cards currently in the horizontal swipe cycle.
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
        // Yield immediately to parent vertical scroll or horizontal swipe.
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final isEntry = ctrl.phase == WalletDeckPhase.entryReveal;
        final easedEntry =
            isEntry ? Curves.easeOutCubic.transform(ctrl.entryProgress) : 1.0;

        // Stage A angled entry transform.
        final entryDy = isEntry ? 140.0 * (1.0 - easedEntry) : 0.0;
        final entryRotZ = isEntry ? -0.38 * (1.0 - easedEntry) : 0.0;
        final entryScale = isEntry ? (0.88 + 0.12 * easedEntry) : 1.0;

        // Stage B 1:1 downward pull-down displacement with gentle resistance.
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

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact stack trigger header bar above the peeking edges
            if (widget.allCards.length >= 2)
              Opacity(
                opacity: rimFade,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'WALLET DECK',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    letterSpacing: 1.15,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        fit: FlexFit.loose,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const ValueKey('all_cards_stack_btn'),
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              widget.onOpenCascade();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: FolioSpacing.sm,
                                vertical: FolioSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: context.folioSurface1,
                                borderRadius:
                                    BorderRadius.circular(FolioRadius.pill),
                                border: Border.all(
                                  color: context.folioBorder,
                                  width: FolioBorders.hairline,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'All Cards (${widget.allCards.length}) \u25BE',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    color: context.folioTextPrimary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.2,
                                  ).tabular,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Layered top-edge rim hint + Hero card with passive Stage B listener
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
                            onHorizontalDragEnd: (details) {
                              if (widget.cycleCards.length < 2 ||
                                  _dragActive ||
                                  ctrl.isDragging) {
                                return;
                              }
                              final vx = details.primaryVelocity ?? 0;
                              if (vx < -260) {
                                HapticFeedback.selectionClick();
                                widget.onSelectCard(
                                  widget
                                      .cycleCards[(safeIdx + 1) %
                                          widget.cycleCards.length]
                                      .id,
                                );
                              } else if (vx > 260) {
                                HapticFeedback.selectionClick();
                                widget.onSelectCard(
                                  widget
                                      .cycleCards[(safeIdx -
                                              1 +
                                              widget.cycleCards.length) %
                                          widget.cycleCards.length]
                                      .id,
                                );
                              }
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
                                      headerTitle: widget.activeCard.bankName,
                                      subtitle: widget.activeCard.cardName,
                                      last4: widget.activeCard.last4,
                                      network: widget.activeCard.network,
                                      badgeText: badge.label,
                                      badgeColor: badge.color,
                                      tiltX: tiltX,
                                      tiltY: tiltY,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Attached Action Tray tucked smoothly behind the hero card's bottom edge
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
    final rem = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    if (card.isPaidThisCycle || rem <= 0) {
      return (label: 'PAID', color: FolioColors.emerald);
    }
    final urgency = DueDateUtils.urgencyFor(
      dueDay: card.dueDay,
      isPaid: false,
    );
    final days = DueDateUtils.daysUntilDue(card.dueDay);
    if (urgency == DueUrgency.critical) {
      return (
        label: days == 0 ? 'DUE TODAY' : '${days}D LEFT',
        color: FolioColors.crimson,
      );
    }
    if (urgency == DueUrgency.warning) {
      return (label: '${days}D LEFT', color: FolioColors.amber);
    }
    return (label: null, color: null);
  }
}

/// Subtle 2-to-3-card layered top-edge rim peeking 4-8dp above the hero card,
/// tinted with the real next-card procedural skins.
class _TopEdgeRimPeek extends StatelessWidget {
  const _TopEdgeRimPeek({required this.peekCards});

  final List<CreditCardEntry> peekCards;

  @override
  Widget build(BuildContext context) {
    final visible = peekCards.take(3).toList();
    // Each peeking card adds a crisp 5dp rim strip (total 5-15dp, compact).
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
                final inset = (i + 1) * 12.0;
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
                          top: Radius.circular(16),
                        ),
                        gradient: LinearGradient(
                          colors: skin.gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.topRight,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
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
