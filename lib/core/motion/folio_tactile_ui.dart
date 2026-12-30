import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/folio_tactile_theme.dart';
import '../theme/folio_theme.dart' show accentLabelEdge;
import 'folio_transitions.dart';

// =============================================================================
// 1. ROLLING SPLIT-DECIMAL HERO BALANCE + BANK PILL + SQUIRCLE ACTION ROW
// =============================================================================

/// Smooth per-digit rolling counter with tabular figures and optional muted
/// decimal portion (e.g. `\u20B97,854` bold + `.43` muted).
class TactileRollingAmount extends StatefulWidget {
  const TactileRollingAmount({
    super.key,
    required this.value,
    required this.wholeText,
    this.decimalText,
    this.fontSize = 44.0,
    this.color,
    this.decimalColor,
  });

  final num value;
  final String wholeText;
  final String? decimalText;
  final double fontSize;
  final Color? color;
  final Color? decimalColor;

  @override
  State<TactileRollingAmount> createState() => _TactileRollingAmountState();
}

class _TactileRollingAmountState extends State<TactileRollingAmount> {
  late num _prev;
  bool _increasing = true;

  @override
  void initState() {
    super.initState();
    _prev = widget.value;
  }

  @override
  void didUpdateWidget(covariant TactileRollingAmount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _prev) {
      _increasing = widget.value >= _prev;
      _prev = widget.value;
    }
  }

  static bool _isDigit(String c) {
    if (c.length != 1) return false;
    final code = c.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final wholeStyle = TextStyle(
      fontSize: widget.fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.4,
      height: 1.08,
      color: widget.color ?? p.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final decStyle = wholeStyle.copyWith(
      fontSize:widget.fontSize*.78,
      color: widget.decimalColor ?? p.textDecimal,
      fontWeight: FontWeight.w700,
    );

    final fullLabel = '${widget.wholeText}${widget.decimalText ?? ''}';
    if (disableAnim) {
      return Semantics(
        label: fullLabel,
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(widget.wholeText, style: wholeStyle, maxLines: 1),
              if (widget.decimalText != null && widget.decimalText!.isNotEmpty)
                Text(widget.decimalText!, style: decStyle, maxLines: 1),
            ],
          ),
        ),
      );
    }

    final chars = widget.wholeText.runes
        .map((r) => String.fromCharCode(r))
        .toList(growable: false);

    return Semantics(
      label: fullLabel,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            ...List<Widget>.generate(chars.length, (i) {
              final ch = chars[i];
              final rightIdx = chars.length - 1 - i;
              if (!_isDigit(ch)) {
                return Text(ch, style: wholeStyle, maxLines: 1);
              }
              final key = ValueKey<String>('td_${rightIdx}_$ch');
              return ClipRect(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 340),
                  switchInCurve: FolioTactileMotion.easeOutExpo,
                  switchOutCurve: FolioTactileMotion.easeOutExpo,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.center,
                    children: [...previous, ?current],
                  ),
                  transitionBuilder: (child, anim) {
                    final isIn = child.key == key;
                    final dy = _increasing ? 0.8 : -0.8;
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0, isIn ? dy : -dy),
                        end: Offset.zero,
                      ).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    );
                  },
                  child: Text(ch, key: key, style: wholeStyle, maxLines: 1),
                ),
              );
            }),
            if (widget.decimalText != null && widget.decimalText!.isNotEmpty)
              Text(widget.decimalText!, style: decStyle, maxLines: 1),
          ],
        ),
      ),
    );
  }
}

/// Centered home hero matching the airy reference layout:
/// `Available balance (i)` -> bold split-decimal amount -> compact bank pill.
class TactileBalanceHero extends StatelessWidget {
  const TactileBalanceHero({
    super.key,
    required this.label,
    required this.value,
    required this.wholeText,
    this.decimalText,
    this.onInfoTap,
    this.pillLabel,
    this.pillIcon,
    this.onPillTap,
  });

  final String label;
  final num value;
  final String wholeText;
  final String? decimalText;
  final VoidCallback? onInfoTap;
  final String? pillLabel;
  final IconData? pillIcon;
  final VoidCallback? onPillTap;

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onInfoTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: p.textMuted,
                  ),
                ),
              ),
              if (onInfoTap != null) ...[
                const SizedBox(width: 5),
                Icon(Icons.info_outline_rounded, size: 15, color: p.textMuted),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        TactileRollingAmount(
          value: value,
          wholeText: wholeText,
          decimalText: decimalText,
          fontSize: 44,
        ),
        if (pillLabel != null) ...[
          const SizedBox(height: 12),
          TactileBounce(
            onTap: onPillTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: p.tile,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: p.surfaceBorder, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (pillIcon != null) ...[
                    Icon(pillIcon, size: 14, color: p.accent),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      pillLabel!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  if (onPillTap != null) ...[
                    const SizedBox(width: 3),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: p.textMuted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Data item for [TactileSquircleActionRow].
@immutable
class TactileActionItem {
  const TactileActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;
}

/// 4-column squircle quick-action strip with guaranteed light/dark contrast:
/// primary tile in `#FF5C1A` white-on-orange, secondary tiles in warm cream /
/// dark graphite with crisp high-contrast icons and labels.
class TactileSquircleActionRow extends StatelessWidget {
  const TactileSquircleActionRow({super.key, required this.items});

  final List<TactileActionItem> items;

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: TactileBounce(
              onTap: items[i].onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: items[i].isPrimary ? p.accent : p.tile,
                  borderRadius: BorderRadius.circular(20),
                  border: items[i].isPrimary
                      ? null
                      : Border.all(color: p.surfaceBorder, width: 0.8),
                  boxShadow: items[i].isPrimary
                      ? [
                          BoxShadow(
                            color: p.accent.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[i].icon,
                      size: 21,
                      color: items[i].isPrimary ? Colors.white : p.textPrimary,
                    ),
                    const SizedBox(height: 7),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        items[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          shadows: items[i].isPrimary ? accentLabelEdge : null,
                          color: items[i].isPrimary
                              ? Colors.white
                              : p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Clean activity row with circular avatar badge, merchant title + timestamp,
/// and right-aligned tabular amount + optional orange action tag.
class TactileActivityRow extends StatelessWidget {
  const TactileActivityRow({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amountText,
    this.isCredit = false,
    this.actionTag,
    this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amountText;
  final bool isCredit;
  final String? actionTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    return TactileBounce(
      pressedScale: 0.98,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: p.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amountText,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isCredit ? p.success : p.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (actionTag != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        actionTag!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: p.accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 2. POPPED ACTIVE-CIRCLE BOTTOM DOCK (HIGH-CONTRAST LIGHT & AMOLED DARK)
// =============================================================================

@immutable
class TactileDockTab {
  const TactileDockTab({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final int badgeCount;
}

/// Tactile floating bottom dock: inactive tabs show crisp icon + tiny label;
/// the active tab springs into a solid `#FF5C1A` circular badge with white icon.
class TactilePoppedDock extends StatelessWidget {
  const TactilePoppedDock({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<TactileDockTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnim
        ? Duration.zero
        : const Duration(milliseconds: 280);

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.dockBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.dockBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: List<Widget>.generate(tabs.length, (i) {
          final tab = tabs[i];
          final selected = i == selectedIndex;
          return Expanded(
            child: Semantics(
              key: ValueKey('dock_tab_$i'),
              button: true,
              selected: selected,
              label: tab.badgeCount > 0
                  ? '${tab.label}, ${tab.badgeCount} overdue'
                  : tab.label,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (!selected) {
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedContainer(
                          duration: duration,
                          curve: FolioTactileMotion.easeOutExpo,
                          width: selected ? 46 : 28,
                          height: selected ? 46 : 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? p.accent : Colors.transparent,
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: p.accent.withValues(alpha: 0.36),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            selected ? (tab.activeIcon ?? tab.icon) : tab.icon,
                            size: selected ? 22 : 20,
                            color: selected ? Colors.white : p.textMuted,
                          ),
                        ),
                        if (tab.badgeCount > 0)
                          Positioned(
                            right: selected ? -2 : -6,
                            top: selected ? -2 : -4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? p.textPrimary : p.danger,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: p.dockBackground,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                tab.badgeCount > 9 ? '9+' : '${tab.badgeCount}',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? p.canvas
                                      : (isDark ? Colors.black : Colors.white),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (!selected) ...[
                      const SizedBox(height: 3),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tab.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: p.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// =============================================================================
// 3. RADIAL TICK GAUGE WITH ANIMATED COIN MARKER + HORIZONTAL RULER SCRUBBER
// =============================================================================

/// Segmented radial tick gauge matching the Savings screen: clockwise animated
/// `#FF5C1A` ticks, bold centered tabular percentage, and an optional golden
/// coin indicator that glides along the active rim while scrubbing.
class TactileRadialTickGauge extends StatelessWidget {
  const TactileRadialTickGauge({
    super.key,
    required this.progress,
    this.size = 114.0,
    this.tickCount = 42,
    this.showCoinTip = false,
  });

  final double progress;
  final double size;
  final int tickCount;
  final bool showCoinTip;

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = progress.clamp(0.0, 1.0);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 300),
      curve: FolioTactileMotion.easeOutExpo,
      builder: (context, value, _) {
        final pct = (value * 100).round();
        return Semantics(
          label: '$pct percent',
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(size),
                  painter: _RadialTickRingPainter(
                    progress: value,
                    tickCount: tickCount,
                    activeColor: p.accent,
                    inactiveColor: isDark
                        ? Colors.white.withValues(alpha: 0.14)
                        : Colors.black.withValues(alpha: 0.09),
                    showCoinTip: showCoinTip,
                  ),
                ),
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: size * 0.18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RadialTickRingPainter extends CustomPainter {
  const _RadialTickRingPainter({
    required this.progress,
    required this.tickCount,
    required this.activeColor,
    required this.inactiveColor,
    required this.showCoinTip,
  });

  final double progress;
  final int tickCount;
  final Color activeColor;
  final Color inactiveColor;
  final bool showCoinTip;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = (size.shortestSide / 2) - 6.0;
    final innerR = outerR - math.min(13.0, outerR * .32);
    final activeTicks = (progress * tickCount).round().clamp(0, tickCount);
    const startAngle = -math.pi / 2;
    final step = (math.pi * 2) / tickCount;

    final paint = Paint()
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < tickCount; i++) {
      final a = startAngle + i * step;
      final isActive = i < activeTicks;
      if (isActive) {
        final t = activeTicks <= 1 ? 1.0 : i / (activeTicks - 1);
        paint.color = Color.lerp(
          activeColor.withValues(alpha: 0.55),
          activeColor,
          t,
        )!;
      } else {
        paint.color = inactiveColor;
      }
      final c = math.cos(a);
      final s = math.sin(a);
      canvas.drawLine(
        Offset(center.dx + innerR * c, center.dy + innerR * s),
        Offset(center.dx + outerR * c, center.dy + outerR * s),
        paint,
      );
    }

    if (showCoinTip && activeTicks > 0) {
      final tipAngle = startAngle + (activeTicks - 1) * step;
      final midR = (innerR + outerR) / 2;
      final tip = Offset(
        center.dx + midR * math.cos(tipAngle),
        center.dy + midR * math.sin(tipAngle),
      );
      // Warm golden coin badge on the leading tick while scrubbing
      canvas.drawCircle(
        tip,
        9.5,
        Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.25),
      );
      canvas.drawCircle(tip, 7.0, Paint()..color = const Color(0xFFFBBF24));
      canvas.drawCircle(
        tip,
        7.0,
        Paint()
          ..color = const Color(0xFFD97706)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadialTickRingPainter old) {
    return old.progress != progress ||
        old.tickCount != tickCount ||
        old.activeColor != activeColor ||
        old.inactiveColor != inactiveColor ||
        old.showCoinTip != showCoinTip;
  }
}

/// Precision horizontal dial/ruler scrubber with spring snap-to-step physics,
/// haptic clicks, edge fades, and `onScrubbingChanged` callback for the gauge coin.
class TactileRulerSlider extends StatefulWidget {
  const TactileRulerSlider({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.onScrubbingChanged,
    this.step = 50.0,
    this.majorStep = 250.0,
    this.tickSpacing = 12.0,
    this.labelFormatter,
  }) : assert(max > min && step > 0);

  final double min;
  final double max;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<bool>? onScrubbingChanged;
  final double step;
  final double majorStep;
  final double tickSpacing;
  final String Function(double v)? labelFormatter;

  @override
  State<TactileRulerSlider> createState() => _TactileRulerSliderState();
}

class _TactileRulerSliderState extends State<TactileRulerSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pos;
  late double _lastStep;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.value.clamp(widget.min, widget.max);
    _lastStep = _snap(initial);
    _pos = AnimationController.unbounded(vsync: this, value: initial);
  }

  @override
  void didUpdateWidget(covariant TactileRulerSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging) {
      final target = widget.value.clamp(widget.min, widget.max);
      if ((target - _pos.value).abs() > 0.01) {
        _lastStep = _snap(target);
        if (MediaQuery.disableAnimationsOf(context)) {
          _pos.value = target;
        } else {
          _pos.animateWith(
            SpringSimulation(
              FolioTactileMotion.settleSpring,
              _pos.value,
              target,
              0.0,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  double _snap(double raw) {
    if (raw >= widget.max) return widget.max;
    final steps = ((raw - widget.min) / widget.step).round();
    return (widget.min + steps * widget.step).clamp(widget.min, widget.max);
  }

  void _emit(double raw) {
    final s = _snap(raw);
    if ((s - _lastStep).abs() > 0.001) {
      _lastStep = s;
      HapticFeedback.selectionClick();
      widget.onChanged(s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tickColor = isDark
        ? Colors.white.withValues(alpha: 0.24)
        : Colors.black.withValues(alpha: 0.16);

    String label(double value) =>
        widget.labelFormatter?.call(value) ?? value.toStringAsFixed(0);
    return Semantics(
      slider: true,
      value: label(_lastStep),
      increasedValue: label(_snap(_lastStep + widget.step)),
      decreasedValue: label(_snap(_lastStep - widget.step)),
      onIncrease: _lastStep >= widget.max
          ? null
          : () => _emit(_lastStep + widget.step),
      onDecrease: _lastStep <= widget.min
          ? null
          : () => _emit(_lastStep - widget.step),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) {
          _dragging = true;
          _pos.stop();
          widget.onScrubbingChanged?.call(true);
        },
        onHorizontalDragUpdate: (d) {
          final delta = (-d.delta.dx / widget.tickSpacing) * widget.step;
          final next = (_pos.value + delta).clamp(widget.min, widget.max);
          _pos.value = next;
          _emit(next);
        },
        onHorizontalDragCancel: () {
          _dragging = false;
          _pos.value = _lastStep;
          widget.onScrubbingChanged?.call(false);
        },
        onHorizontalDragEnd: (d) {
          _dragging = false;
          widget.onScrubbingChanged?.call(false);
          final vel =
              (-(d.primaryVelocity ?? 0.0) / widget.tickSpacing) *
              widget.step *
              0.14;
          final snapped = _snap(
            (_pos.value + vel).clamp(widget.min, widget.max),
          );
          _emit(snapped);
          if (MediaQuery.disableAnimationsOf(context)) {
            _pos.value = snapped;
          } else {
            _pos.animateWith(
              SpringSimulation(
                FolioTactileMotion.settleSpring,
                _pos.value,
                snapped,
                0.0,
              ),
            );
          }
        },
        child: SizedBox(
          height: 74,
          width: double.infinity,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
              stops: [0.0, 0.14, 0.86, 1.0],
            ).createShader(bounds),
            child: AnimatedBuilder(
              animation: _pos,
              builder: (context, _) => CustomPaint(
                painter: _TactileRulerPainter(
                  current: _pos.value,
                  min: widget.min,
                  max: widget.max,
                  step: widget.step,
                  majorStep: widget.majorStep,
                  spacing: widget.tickSpacing,
                  accent: p.accent,
                  tickColor: tickColor,
                  labelColor: p.textMuted,
                  formatter: widget.labelFormatter,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TactileRulerPainter extends CustomPainter {
  const _TactileRulerPainter({
    required this.current,
    required this.min,
    required this.max,
    required this.step,
    required this.majorStep,
    required this.spacing,
    required this.accent,
    required this.tickColor,
    required this.labelColor,
    required this.formatter,
  });

  final double current;
  final double min;
  final double max;
  final double step;
  final double majorStep;
  final double spacing;
  final Color accent;
  final Color tickColor;
  final Color labelColor;
  final String Function(double v)? formatter;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final baseY = size.height * 0.54;
    final total = ((max - min) / step).round();
    final majorEvery = (majorStep / step).round().clamp(1, 1000);

    final minorPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final majorPaint = Paint()
      ..color = tickColor.withValues(alpha: (tickColor.a * 1.7).clamp(0.0, 1.0))
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final half = (size.width / (2 * spacing)).ceil() + 2;
    final centerStep = ((current - min) / step).round();
    final start = (centerStep - half).clamp(0, total);
    final end = (centerStep + half).clamp(0, total);

    for (var i = start; i <= end; i++) {
      final v = min + i * step;
      final dx = cx + ((v - current) / step) * spacing;
      final major = i % majorEvery == 0;
      final h = major ? 15.0 : 8.5;
      canvas.drawLine(
        Offset(dx, baseY - h),
        Offset(dx, baseY + h * 0.45),
        major ? majorPaint : minorPaint,
      );
      if (major) {
        final tp = TextPainter(
          text: TextSpan(
            text: formatter?.call(v) ?? v.toStringAsFixed(0),
            style: TextStyle(
              color: labelColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(dx - tp.width / 2, baseY + 12));
        tp.dispose();
      }
    }

    canvas.drawLine(
      Offset(cx, baseY - 22),
      Offset(cx, baseY + 12),
      Paint()
        ..color = accent
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TactileRulerPainter old) {
    return old.current != current ||
        old.accent != accent ||
        old.tickColor != tickColor ||
        old.labelColor != labelColor ||
        old.min != min ||
        old.max != max ||
        old.step != step ||
        old.majorStep != majorStep ||
        old.spacing != spacing ||
        old.formatter != formatter;
  }
}

// =============================================================================
// 4. STITCHED LEATHER WALLET POCKET CAROUSEL (WITH TUCK-IN + CLASP MORPH)
// =============================================================================

@immutable
class PocketAccountCard {
  const PocketAccountCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.last4,
    required this.colors,
    this.icon = Icons.account_balance_rounded,
  });

  final String id;
  final String title;
  final String subtitle;
  final String last4;
  final List<Color> colors;
  final IconData icon;
}

enum PocketLinkPhase { idle, connecting, linked }

/// Stitched leather wallet pocket selector: cards peek out the top, glide
/// smoothly across bank chips, physically tuck deeper into the pocket while
/// linking, and morph the clasp from `#FF5C1A` to an emerald checkmark.
class TactileWalletPocketPicker extends StatelessWidget {
  const TactileWalletPocketPicker({
    super.key,
    required this.cards,
    required this.selectedIndex,
    required this.onSelected,
    this.phase = PocketLinkPhase.idle,
    this.brandLabel = 'folio',
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.secondaryLabel,
    this.onSecondaryAction,
  });

  final List<PocketAccountCard> cards;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final PocketLinkPhase phase;
  final String brandLabel;
  final String primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    final p = FolioTactilePalette.of(context);
    final activeIdx = selectedIndex.clamp(0, cards.length - 1);
    final active = cards[activeIdx];
    final paintOrder = List.generate(cards.length, (i) => i)
      ..sort((a, b) => (b - activeIdx).abs().compareTo((a - activeIdx).abs()));
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final dur = disableAnim ? Duration.zero : const Duration(milliseconds: 360);
    final tucked = phase != PocketLinkPhase.idle;
    final linked = phase == PocketLinkPhase.linked;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (d) {
            if (phase == PocketLinkPhase.connecting) return;
            final v = d.primaryVelocity ?? 0;
            if (v < -150 && activeIdx < cards.length - 1) {
              HapticFeedback.selectionClick();
              onSelected(activeIdx + 1);
            } else if (v > 150 && activeIdx > 0) {
              HapticFeedback.selectionClick();
              onSelected(activeIdx - 1);
            }
          },
          child: ClipRect(
            child: SizedBox(
              height: 210,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  for (final i in paintOrder)
                    _PocketCardSlide(
                      key: ValueKey(cards[i].id),
                      card: cards[i],
                      offset: i - activeIdx,
                      tucked: tucked && i == activeIdx,
                      duration: dur,
                    ),
                  Positioned(
                    bottom: 0,
                    child: Container(
                      width: 280,
                      height: 112,
                      decoration: BoxDecoration(
                        color: p.pocketLeather,
                        borderRadius: BorderRadius.circular(26),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(p.pocketLeather, Colors.white, 0.08)!,
                            p.pocketLeather,
                            Color.lerp(p.pocketLeather, Colors.black, 0.22)!,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.26),
                            blurRadius: 22,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: _StitchedEdgePainter(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                brandLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              AnimatedContainer(
                                duration: dur,
                                curve: FolioTactileMotion.easeOutExpo,
                                width: 54,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: linked ? p.success : p.accent,
                                  borderRadius: BorderRadius.circular(13),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (linked ? p.success : p.accent)
                                          .withValues(alpha: 0.42),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: dur,
                                    child: Icon(
                                      linked
                                          ? Icons.check_rounded
                                          : Icons.credit_card_rounded,
                                      key: ValueKey<bool>(linked),
                                      color: Colors.white,
                                      size: 20,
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
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: dur,
          child: Column(
            key: ValueKey<String>('${active.id}_$phase'),
            children: [
              Text(
                switch (phase) {
                  PocketLinkPhase.idle => active.title,
                  PocketLinkPhase.connecting => 'Selecting ${active.title}...',
                  PocketLinkPhase.linked => '${active.title} selected',
                },
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${active.subtitle} \u2022\u2022 ${active.last4}',
                style: TextStyle(
                  fontSize: 13,
                  color: p.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: p.tile,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List<Widget>.generate(cards.length, (i) {
                final c = cards[i];
                final isSel = i == activeIdx;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    button: true,
                    selected: isSel,
                    label: '${c.title} ${c.last4}',
                    child: TactileBounce(
                      onTap: phase == PocketLinkPhase.connecting
                          ? null
                          : () => onSelected(i),
                      child: AnimatedContainer(
                        duration: dur,
                        curve: FolioTactileMotion.easeOutExpo,
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSel ? p.surface : Colors.transparent,
                          border: Border.all(
                            color: isSel ? p.accent : Colors.transparent,
                            width: 2.0,
                          ),
                        ),
                        child: Icon(
                          c.icon,
                          size: 18,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Color.lerp(c.colors.first, Colors.white, .55)
                              : c.colors.first,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: TactileBounce(
            onTap: phase == PocketLinkPhase.connecting ? null : onPrimaryAction,
            child: AnimatedContainer(
              duration: dur,
              height: 52,
              decoration: BoxDecoration(
                color: phase == PocketLinkPhase.connecting
                    ? p.accentSoft
                    : p.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Text(
                  primaryActionLabel,
                  style: TextStyle(
                    shadows: phase == PocketLinkPhase.connecting
                        ? null
                        : accentLabelEdge,
                    color: phase == PocketLinkPhase.connecting
                        ? p.textPrimary
                        : Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (secondaryLabel != null && onSecondaryAction != null) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: onSecondaryAction,
            child: Text(
              secondaryLabel!,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.textMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PocketCardSlide extends StatelessWidget {
  const _PocketCardSlide({
    super.key,
    required this.card,
    required this.offset,
    required this.tucked,
    required this.duration,
  });

  final PocketAccountCard card;
  final int offset;
  final bool tucked;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final isCenter = offset == 0;
    final dx = offset * 236.0;
    final bottom = isCenter ? (tucked ? 44.0 : 66.0) : 50.0;
    final scale = isCenter ? (tucked ? 0.96 : 1.0) : 0.84;
    final opacity = offset.abs() > 1 ? 0.0 : (isCenter ? 1.0 : 0.45);

    return AnimatedPositioned(
      duration: duration,
      curve: FolioTactileMotion.easeOutExpo,
      bottom: bottom,
      child: AnimatedOpacity(
        duration: duration,
        opacity: opacity,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: dx),
          duration: duration,
          curve: FolioTactileMotion.easeOutExpo,
          builder: (context, tx, child) => Transform.translate(
            offset: Offset(tx, 0),
            child: Transform.scale(scale: scale, child: child),
          ),
          child: Container(
            width: 244,
            height: 134,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: card.colors,
              ),
              boxShadow: [
                BoxShadow(
                  color: card.colors.first.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(card.icon, color: Colors.white, size: 18),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        card.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '\u2022\u2022\u2022\u2022 ${card.last4}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StitchedEdgePainter extends CustomPainter {
  const _StitchedEdgePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    const inset = 8.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            inset,
            inset,
            size.width - inset * 2,
            size.height - inset * 2,
          ),
          const Radius.circular(19),
        ),
      );
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, (d + 5.0).clamp(0.0, metric.length)),
          paint,
        );
        d += 9.5;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StitchedEdgePainter old) => old.color != color;
}

// =============================================================================
// 5. STAGGERED SOFT-TILE CALCULATOR KEYPAD
// =============================================================================

/// Soft-peach operator pills (`+`, `-`, `\u00D7`, `\u00F7`) + staggered-entrance warm
/// squircle numeric keypad with spring press-rebound.
class TactileCalculatorPad extends StatefulWidget {
  const TactileCalculatorPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onDecimal,
    this.onOperator,
    this.showOperators = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onDecimal;
  final ValueChanged<String>? onOperator;
  final bool showOperators;

  @override
  State<TactileCalculatorPad> createState() => _TactileCalculatorPadState();
}

class _TactileCalculatorPadState extends State<TactileCalculatorPad>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1.0;
    } else {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Widget _staggerRow(int rowIndex, Widget child) {
    final start = (rowIndex * 0.12).clamp(0.0, 0.55);
    final end = (start + 0.45).clamp(0.0, 1.0);
    return AnimatedBuilder(
      animation: _enter,
      builder: (context, inner) {
        final t = Interval(
          start,
          end,
          curve: FolioTactileMotion.easeOutExpo,
        ).transform(_enter.value);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 14),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    const gap = 10.0;

    Widget keyBox({
      required Widget child,
      required VoidCallback onTap,
      required Color fill,
      double height = 52,
      required String label,
    }) {
      return Expanded(
        child: Semantics(
          button: true,
          label: label,
          child: TactileBounce(
            pressedScale: 0.92,
            onTap: onTap,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(child: child),
            ),
          ),
        ),
      );
    }

    Widget numRow(int rowIdx, List<String> digits) {
      return _staggerRow(
        rowIdx,
        Row(
          children: [
            for (var i = 0; i < digits.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              keyBox(
                fill: p.tile,
                label: digits[i],
                onTap: () => widget.onDigit(digits[i]),
                child: Text(
                  digits[i],
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    const ops = ['+', '-', '\u00D7', '\u00F7'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showOperators && widget.onOperator != null) ...[
          _staggerRow(
            0,
            Row(
              children: [
                for (var i = 0; i < ops.length; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  keyBox(
                    fill: p.operatorTile,
                    height: 38,
                    label: ops[i],
                    onTap: () => widget.onOperator!(ops[i]),
                    child: Text(
                      ops[i],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: p.operatorText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: gap),
        ],
        numRow(1, const ['1', '2', '3']),
        const SizedBox(height: gap),
        numRow(2, const ['4', '5', '6']),
        const SizedBox(height: gap),
        numRow(3, const ['7', '8', '9']),
        const SizedBox(height: gap),
        _staggerRow(
          4,
          Row(
            children: [
              keyBox(
                fill: p.tile,
                label: 'Decimal point',
                onTap: widget.onDecimal ?? () {},
                child: Text(
                  '.',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: gap),
              keyBox(
                fill: p.tile,
                label: '0',
                onTap: () => widget.onDigit('0'),
                child: Text(
                  '0',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: gap),
              keyBox(
                fill: p.tile,
                label: 'Backspace',
                onTap: widget.onBackspace,
                child: Icon(
                  Icons.backspace_outlined,
                  size: 20,
                  color: p.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// 6. CELEBRATORY CONFIRMATION SCREENS (WALLET WAVE & COIN-STACK SAVINGS)
// =============================================================================

@immutable
class ConfirmationMetric {
  const ConfirmationMetric({required this.label, required this.value});
  final String label;
  final String value;
}

enum ConfirmationStyle { walletWave, savingsCoins }

/// Full tactile confirmation stage matching both confirmation screens in the
/// reference: curved `#FF5C1A` envelope/coin header OR rising coin-stack burst
/// with confetti, animated progress bar, and summary card.
class TactileConfirmationView extends StatefulWidget {
  const TactileConfirmationView({
    super.key,
    required this.style,
    required this.eyebrow,
    required this.amountText,
    required this.subtitle,
    required this.onDone,
    this.doneLabel = 'Done',
    this.progressLabel,
    this.progress,
    this.metrics = const [],
  });

  final ConfirmationStyle style;
  final String eyebrow;
  final String amountText;
  final String subtitle;
  final VoidCallback onDone;
  final String doneLabel;
  final String? progressLabel;
  final double? progress;
  final List<ConfirmationMetric> metrics;

  @override
  State<TactileConfirmationView> createState() =>
      _TactileConfirmationViewState();
}

class _TactileConfirmationViewState extends State<TactileConfirmationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1.0;
    } else {
      _anim.forward();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    final isWave = widget.style == ConfirmationStyle.walletWave;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isWave)
          SizedBox(
            height: 228,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  bottom: 26,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    child: CustomPaint(
                      painter: _WalletWaveArtPainter(
                        accent: p.accent,
                        anim: _anim,
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _anim,
                  builder: (context, child) {
                    final s = disableAnim
                        ? 1.0
                        : FolioTactileMotion.easeOutExpo.transform(
                            (_anim.value * 1.4).clamp(0.0, 1.0),
                          );
                    return Transform.scale(scale: 0.5 + 0.5 * s, child: child);
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: p.inverseButtonBg,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: p.inverseButtonFg,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(
              painter: _CoinStackBurstPainter(accent: p.accent, anim: _anim),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          widget.eyebrow,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.amountText,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
            color: p.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.subtitle,
          style: TextStyle(fontSize: 13, color: p.textMuted),
        ),
        if (widget.progress != null) ...[
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  widget.progressLabel ?? 'Goal progress',
                  style: TextStyle(fontSize: 12.5, color: p.textMuted),
                ),
              ),
              Text(
                '${(widget.progress!.clamp(0.0, 1.0) * 100).round()}%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: 0,
                end: widget.progress!.clamp(0.0, 1.0),
              ),
              duration: disableAnim
                  ? Duration.zero
                  : const Duration(milliseconds: 500),
              curve: FolioTactileMotion.easeOutExpo,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: p.tile,
                valueColor: AlwaysStoppedAnimation<Color>(p.accent),
              ),
            ),
          ),
        ],
        if (widget.metrics.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: p.tile,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (var i = 0; i < widget.metrics.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          widget.metrics[i].label,
                          style: TextStyle(fontSize: 13.5, color: p.textMuted),
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.metrics[i].value,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: TactileBounce(
            onTap: widget.onDone,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: isWave ? p.inverseButtonBg : p.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Text(
                  widget.doneLabel,
                  style: TextStyle(
                    shadows: isWave ? null : accentLabelEdge,
                    color: isWave ? p.inverseButtonFg : Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WalletWaveArtPainter extends CustomPainter {
  _WalletWaveArtPainter({required this.accent, required this.anim})
    : super(repaint: anim);

  final Color accent;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = FolioTactileMotion.easeOutExpo.transform(anim.value);
    final wave = Path()
      ..lineTo(0, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.64,
        size.width,
        size.height * 0.90,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(wave, Paint()..color = accent);

    // Rising envelope + receipt card + coin illustration
    final cx = size.width / 2;
    final cy = size.height * 0.52 + (1.0 - t) * 26.0;
    final outline = Paint()
      ..color = const Color(0xFF1A1A22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;

    final envRect = Rect.fromCenter(
      center: Offset(cx, cy + 10),
      width: 112,
      height: 70,
    );
    final flap = Path()
      ..moveTo(envRect.left, envRect.top)
      ..lineTo(cx, envRect.top - 26)
      ..lineTo(envRect.right, envRect.top)
      ..close();
    canvas.drawPath(flap, Paint()..color = const Color(0xFF9381FF));
    canvas.drawPath(flap, outline);

    final slip = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy - 8 * t), width: 82, height: 54),
      const Radius.circular(10),
    );
    canvas.drawRRect(slip, Paint()..color = const Color(0xFFFFFDF7));
    canvas.drawRRect(slip, outline);

    final body = RRect.fromRectAndRadius(envRect, const Radius.circular(14));
    canvas.drawRRect(body, Paint()..color = const Color(0xFFC4B5FD));
    canvas.drawRRect(body, outline);

    // Golden coin badge
    final coinCenter = Offset(envRect.right - 2, envRect.bottom - 14);
    canvas.drawCircle(
      coinCenter,
      19 * t.clamp(0.4, 1.0),
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawCircle(coinCenter, 19 * t.clamp(0.4, 1.0), outline);

    // Four-point sparkles
    _drawSparkle(canvas, Offset(cx - 72, cy - 26), 10 * t, outline);
    _drawSparkle(canvas, Offset(cx + 68, cy - 30), 12 * t, outline);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint outline) {
    if (r < 1) return;
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFFFF4D6));
    canvas.drawPath(p, outline..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant _WalletWaveArtPainter old) =>
      old.accent != accent;
}

class _CoinStackBurstPainter extends CustomPainter {
  _CoinStackBurstPainter({required this.accent, required this.anim})
    : super(repaint: anim);

  final Color accent;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = FolioTactileMotion.easeOutExpo.transform(anim.value);
    final cx = size.width / 2;
    final baseY = size.height * 0.78;
    final outline = Paint()
      ..color = const Color(0xFF1A1A22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    // Confetti burst
    const confetti = [
      Color(0xFFFF5C1A),
      Color(0xFFFBBF24),
      Color(0xFF818CF8),
      Color(0xFF34D399),
    ];
    for (var i = 0; i < 14; i++) {
      final a = -math.pi * 0.92 + (i / 13) * math.pi * 0.84;
      final r = (46.0 + (i % 3) * 24.0) * t;
      final pos = Offset(
        cx + math.cos(a) * r * 1.25,
        baseY - 36 + math.sin(a) * r * 0.95,
      );
      canvas.drawCircle(
        pos,
        i.isEven ? 3.4 : 2.3,
        Paint()
          ..color = confetti[i % confetti.length].withValues(
            alpha: (1.0 - t * 0.25).clamp(0.0, 1.0),
          ),
      );
    }

    // Left shorter orange coin stack + right taller golden coin stack
    void drawStack(double x, int count, Color fill) {
      final visible = (count * t).ceil().clamp(1, count);
      for (var i = 0; i < visible; i++) {
        final y = baseY - (i * 9.5);
        final rect = Rect.fromCenter(
          center: Offset(x, y),
          width: 46,
          height: 14,
        );
        canvas.drawOval(rect, Paint()..color = fill);
        canvas.drawOval(rect, outline);
      }
    }

    drawStack(cx - 26, 4, const Color(0xFFFB923C));
    drawStack(cx + 16, 7, const Color(0xFFFDE047));

    // Centered dark check circle
    final badge = Offset(cx - 4, baseY + 4);
    canvas.drawCircle(
      badge,
      15 * t.clamp(0.5, 1.0),
      Paint()..color = const Color(0xFF18181B),
    );
    final check = Path()
      ..moveTo(badge.dx - 5, badge.dy)
      ..lineTo(badge.dx - 1, badge.dy + 4)
      ..lineTo(badge.dx + 6, badge.dy - 4);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CoinStackBurstPainter old) =>
      old.accent != accent;
}
