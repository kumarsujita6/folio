import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/folio_motion.dart';
import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';

/// Custom tactile 52x30dp stadium switch with bubbly spring travel and a
/// capsule-stretching thumb (`24dp -> 29dp -> 24dp`) on press and toggle.
class FolioBubbleSwitch extends StatefulWidget {
  const FolioBubbleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;

  static const double trackWidth = 52.0;
  static const double trackHeight = 30.0;
  static const double thumbSize = 24.0;
  static const double thumbStretchedWidth = 29.0;
  static const double trackPadding = 3.0;

  @override
  State<FolioBubbleSwitch> createState() => _FolioBubbleSwitchState();
}

class _FolioBubbleSwitchState extends State<FolioBubbleSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _posCtrl;
  bool _pressing = false;

  @override
  void initState() {
    super.initState();
    _posCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.value ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant FolioBubbleSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final target = widget.value ? 1.0 : 0.0;
      if (MediaQuery.disableAnimationsOf(context)) {
        _posCtrl.value = target;
      } else {
        _posCtrl.animateWith(
          SpringSimulation(
            FolioMotion.bubbleSpring,
            _posCtrl.value,
            target,
            0.0,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _posCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    final cb = widget.onChanged;
    if (cb == null) return;
    HapticFeedback.lightImpact();
    cb(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final enabled = widget.onChanged != null;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final activeTrack = widget.activeColor ??
        (isDark ? FolioColors.champagneGold : FolioColors.lightPrimaryCta);
    final inactiveTrack = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.08);
    final inactiveBorder = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.black.withValues(alpha: 0.10);

    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      button: true,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressing = true) : null,
          onTapCancel: enabled ? () => setState(() => _pressing = false) : null,
          onTapUp: enabled ? (_) => setState(() => _pressing = false) : null,
          onTap: enabled ? _handleTap : null,
          child: SizedBox(
            width: FolioBubbleSwitch.trackWidth,
            height: FolioBubbleSwitch.trackHeight,
            child: AnimatedBuilder(
              animation: _posCtrl,
              builder: (context, _) {
                final raw = _posCtrl.value;
                final clamped = raw.clamp(0.0, 1.0);
                // Stretch thumb smoothly into a capsule during press or mid-travel.
                final midTravelStretch = disableAnim
                    ? 0.0
                    : math.sin(clamped * math.pi) * 5.0;
                final pressStretch = (_pressing && !disableAnim) ? 5.0 : 0.0;
                final thumbW = FolioBubbleSwitch.thumbSize +
                    math.max(midTravelStretch, pressStretch);

                final trackColor = Color.lerp(
                  inactiveTrack,
                  activeTrack,
                  clamped,
                )!;
                final borderColor = Color.lerp(
                  inactiveBorder,
                  activeTrack,
                  clamped,
                )!;

                final innerW = FolioBubbleSwitch.trackWidth -
                    (FolioBubbleSwitch.trackPadding * 2);
                final maxLeft = innerW - thumbW;
                final left = (clamped * maxLeft).clamp(0.0, maxLeft);

                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(FolioRadius.pill),
                    border: Border.all(
                      color: borderColor,
                      width: FolioBorders.hairline,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(
                      FolioBubbleSwitch.trackPadding,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: left,
                          top: 0,
                          width: thumbW,
                          height: FolioBubbleSwitch.thumbSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                FolioRadius.pill,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x30000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
