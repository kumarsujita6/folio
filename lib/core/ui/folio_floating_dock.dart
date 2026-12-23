import 'dart:ui';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/folio_motion.dart';
import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';

/// Descriptor for a single destination inside [FolioFloatingDock].
class FolioDockItem {
  const FolioDockItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badgeCount;
}

/// Floating frosted-glass capsule navigation dock with a spring-gliding liquid
/// active pill, bubbly icon pop on switch, and refined corner micro-badges.
class FolioFloatingDock extends StatefulWidget {
  const FolioFloatingDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FolioDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double dockHeight = 64.0;
  static const double bottomMargin = 14.0;
  static const double horizontalMargin = 20.0;
  static const double totalChromeHeight = dockHeight + bottomMargin + 10.0;

  /// Bottom scroll padding so list content glides cleanly behind the dock
  /// and scrolls completely above it.
  static double scrollBottomPadding(BuildContext context) {
    return 104.0 + MediaQuery.viewPaddingOf(context).bottom;
  }

  @override
  State<FolioFloatingDock> createState() => _FolioFloatingDockState();
}

class _FolioFloatingDockState extends State<FolioFloatingDock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideCtrl;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant FolioFloatingDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final target = widget.selectedIndex.toDouble();
      if (MediaQuery.disableAnimationsOf(context)) {
        _slideCtrl.value = target;
      } else {
        _slideCtrl.animateWith(
          SpringSimulation(
            FolioMotion.bubbleSpring,
            _slideCtrl.value,
            target,
            0.0,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final count = widget.items.length;
    if (count == 0) return const SizedBox.shrink();

    final outerBorderColor =
        isDark ? FolioBorders.darkGlass : FolioBorders.lightGlass;
    final topRimColor =
        isDark ? FolioBorders.darkDockRim : FolioBorders.lightDockRim;
    final activePillColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFF111115).withValues(alpha: 0.08);
    final activePillBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.05);
    final badgeCutoutColor =
        isDark ? const Color(0xFF17171E) : const Color(0xFFF6F7F9);

    return Container(
      height: FolioFloatingDock.dockHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FolioRadius.dock),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.52 : 0.10),
            blurRadius: 28,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(FolioRadius.dock),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.folioDock,
              borderRadius: BorderRadius.circular(FolioRadius.dock),
              border: Border.all(
                color: outerBorderColor,
                width: FolioBorders.hairline,
              ),
            ),
            child: Stack(
              children: [
                // Subtle luminous top-edge hairline rim for glass depth.
                Positioned(
                  left: 20,
                  right: 20,
                  top: 0,
                  height: 1.0,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            topRimColor.withValues(alpha: 0.0),
                            topRimColor,
                            topRimColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final tabWidth = constraints.maxWidth / count;
                      final pillHeight = constraints.maxHeight;

                      return Stack(
                        children: [
                          // Spring-gliding liquid active pill behind active tab.
                          AnimatedBuilder(
                            animation: _slideCtrl,
                            builder: (context, _) {
                              final maxIdx = (count - 1).toDouble();
                              final pos = _slideCtrl.value.clamp(
                                -0.12,
                                maxIdx + 0.12,
                              );
                              return Positioned(
                                left: pos * tabWidth,
                                top: 0,
                                width: tabWidth,
                                height: pillHeight,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: activePillColor,
                                    borderRadius: BorderRadius.circular(
                                      FolioRadius.pill,
                                    ),
                                    border: Border.all(
                                      color: activePillBorder,
                                      width: 0.75,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          // Tab buttons
                          Row(
                            children: [
                              for (var i = 0; i < count; i++)
                                Expanded(
                                  child: _DockTabButton(
                                    key: ValueKey('dock_tab_$i'),
                                    item: widget.items[i],
                                    selected: i == widget.selectedIndex,
                                    badgeCutoutColor: badgeCutoutColor,
                                    onTap: () {
                                      if (i != widget.selectedIndex) {
                                        HapticFeedback.lightImpact();
                                        widget.onSelected(i);
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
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

class _DockTabButton extends StatefulWidget {
  const _DockTabButton({
    super.key,
    required this.item,
    required this.selected,
    required this.badgeCutoutColor,
    required this.onTap,
  });

  final FolioDockItem item;
  final bool selected;
  final Color badgeCutoutColor;
  final VoidCallback onTap;

  @override
  State<_DockTabButton> createState() => _DockTabButtonState();
}

class _DockTabButtonState extends State<_DockTabButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popCtrl;
  late final Animation<double> _popScale;

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0,
    );
    _popScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.85, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 48,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 52,
      ),
    ]).animate(_popCtrl);
  }

  @override
  void didUpdateWidget(covariant _DockTabButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.selected && widget.selected) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _popCtrl.value = 1.0;
      } else {
        _popCtrl.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = context.folioTextPrimary;
    final inactiveColor = context.folioTextMuted;
    final badgeColor = context.isDark ? FolioColors.rose : FolioColors.roseLight;
    final iconColor = widget.selected ? activeColor : inactiveColor;
    final badgeCount = widget.item.badgeCount;

    return Semantics(
      selected: widget.selected,
      button: true,
      label: badgeCount > 0
          ? '${widget.item.label}, $badgeCount due'
          : widget.item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _popScale,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      widget.selected
                          ? widget.item.activeIcon
                          : widget.item.icon,
                      size: 20,
                      color: iconColor,
                    ),
                    if (badgeCount > 0)
                      Positioned(
                        right: -10,
                        top: -5,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 3.5),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(
                              FolioRadius.pill,
                            ),
                            border: Border.all(
                              color: widget.badgeCutoutColor,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              badgeCount > 9 ? '9+' : '$badgeCount',
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                              ).tabular,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.item.label,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontFamily: FolioTypography.fontFamily,
                    fontSize: 10.5,
                    fontWeight:
                        widget.selected ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: 0.1,
                    color: iconColor,
                    height: 1.0,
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
