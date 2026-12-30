// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'curves.dart';
import 'springs.dart';

/// Velocity-continuous segmented control driven by [MotionSprings.bubble].
///
/// Rapidly switching targets preserves the active pill's current velocity.
/// Each option exposes button and selected semantics, uses
/// [FontFeature.tabularFigures] for numeric labels, and jumps directly to the
/// target slot when `MediaQuery.disableAnimationsOf(context)` is `true`.
class SlidingPillTrack extends StatefulWidget {
  const SlidingPillTrack({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 40.0,
    this.allowReselect = false,
    this.trackColor,
    this.pillColor,
    this.activeTextColor,
    this.inactiveTextColor,
  });

  /// Segment labels laid out evenly across the track width.
  final List<String> labels;

  /// Index of the currently selected segment.
  final int selectedIndex;

  /// Invoked when the user selects a different segment.
  final ValueChanged<int> onChanged;

  /// Total track height in logical pixels.
  final double height;
  final bool allowReselect;

  /// Optional background color for the outer pill track.
  final Color? trackColor;

  /// Optional fill color for the sliding active thumb.
  final Color? pillColor;

  /// Optional text color for the active segment label.
  final Color? activeTextColor;

  /// Optional text color for inactive segment labels.
  final Color? inactiveTextColor;

  @override
  State<SlidingPillTrack> createState() => _SlidingPillTrackState();
}

class _SlidingPillTrackState extends State<SlidingPillTrack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _position;

  @override
  void initState() {
    super.initState();
    _position = AnimationController.unbounded(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant SlidingPillTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final target = widget.selectedIndex.toDouble();
      if (MediaQuery.disableAnimationsOf(context)) {
        _position.value = target;
      } else {
        _position.animateWith(
          SpringSimulation(
            MotionSprings.bubble,
            _position.value,
            target,
            _position.velocity,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.labels.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackFill = widget.trackColor ??
        (isDark
            ? const Color(0xFF14141A)
            : Colors.black.withValues(alpha: 0.05));
    final pillFill =
        widget.pillColor ?? (isDark ? const Color(0xFF23232E) : Colors.white);
    final activeText = widget.activeTextColor ??
        (isDark ? const Color(0xFFF5F5F7) : const Color(0xFF111115));
    final inactiveText = widget.inactiveTextColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.58)
            : Colors.black.withValues(alpha: 0.55));
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    const inset = 3.0;

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(inset),
      decoration: BoxDecoration(
        color: trackFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1.0),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = widget.labels.length;
          final slotWidth = constraints.maxWidth / count;

          return Stack(
            children: [
              AnimatedBuilder(
                animation: _position,
                builder: (context, _) {
                  final clamped =
                      _position.value.clamp(-0.08, count - 1 + 0.08);
                  return Positioned(
                    left: clamped * slotWidth,
                    top: 0,
                    bottom: 0,
                    width: slotWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pillFill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.06),
                          width: 1.0,
                        ),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: List<Widget>.generate(count, (index) {
                  final isSelected = index == widget.selectedIndex;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label: widget.labels[index],
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!isSelected || widget.allowReselect) {
                            HapticFeedback.selectionClick();
                            widget.onChanged(index);
                          }
                        },
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AnimatedDefaultTextStyle(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                          ? Duration.zero
                                          : const Duration(milliseconds: 180),
                                  style: DefaultTextStyle.of(context)
                                      .style
                                      .copyWith(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color:
                                        isSelected ? activeText : inactiveText,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  child: Text(
                                    widget.labels[index],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Animated icon transition combining fade, scale, and subtle rotation.
///
/// Updates immediately without animation when
/// `MediaQuery.disableAnimationsOf(context)` is `true`.
class MorphIcon extends StatelessWidget {
  const MorphIcon({
    super.key,
    required this.icon,
    required this.stateKey,
    this.size = 18.0,
    this.color,
    this.duration = const Duration(milliseconds: 240),
  });

  /// Icon glyph to display for the current state.
  final IconData icon;

  /// Key identifying the current logical state; changing it triggers the morph.
  final Object stateKey;

  /// Icon size in logical pixels.
  final double size;

  /// Optional icon tint color.
  final Color? color;

  /// Duration of the cross-transition between icons.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final child = Icon(
      icon,
      key: ValueKey<Object>(stateKey),
      size: size,
      color: color,
    );
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: MotionCurves.easeOutExpo,
      switchOutCurve: MotionCurves.fastExit,
      transitionBuilder: (widget, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.72, end: 1.0).animate(animation),
            child: RotationTransition(
              turns: Tween<double>(begin: -0.06, end: 0.0).animate(animation),
              child: widget,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
