// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'curves.dart';

/// Per-digit directional rolling numeric counter with tabular figures.
///
/// Supply both numeric [value] (used to determine upward or downward roll
/// direction) and [formattedText] (for example `'$4,820.50'` or `'\u20B91,53,120'`)
/// so locale-specific separators and currency symbols are preserved verbatim.
///
/// Digits are rendered with [FontFeature.tabularFigures] to prevent horizontal
/// jitter while changing, wrapped in a single [Semantics] node using
/// [formattedText]. When `MediaQuery.disableAnimationsOf(context)` is `true`,
/// updates render immediately without rolling transitions.
class MotionNumberFlow extends StatefulWidget {
  const MotionNumberFlow({
    super.key,
    required this.value,
    required this.formattedText,
    this.style,
    this.duration = const Duration(milliseconds: 420),
    this.curve = MotionCurves.easeOutExpo,
    this.enableFadeMask = true,
  });

  /// Underlying numeric value compared against the previous value for roll direction.
  final num value;

  /// Pre-formatted display string whose digits animate independently.
  final String formattedText;

  /// Base text style; [FontFeature.tabularFigures] is applied automatically.
  final TextStyle? style;

  /// Duration of each per-digit slide and fade transition.
  final Duration duration;

  /// Easing curve applied to entering and exiting digits.
  final Curve curve;

  /// Whether to soften the top and bottom edges of rolling digits with a gradient mask.
  final bool enableFadeMask;

  @override
  State<MotionNumberFlow> createState() => _MotionNumberFlowState();
}

class _MotionNumberFlowState extends State<MotionNumberFlow> {
  late num _lastValue;
  bool _isIncreasing = true;

  @override
  void initState() {
    super.initState();
    _lastValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant MotionNumberFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _lastValue) {
      _isIncreasing = widget.value >= _lastValue;
      _lastValue = widget.value;
    }
  }

  static bool _isDigit(String ch) {
    if (ch.length != 1) return false;
    final code = ch.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = (widget.style ?? DefaultTextStyle.of(context).style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    if (MediaQuery.disableAnimationsOf(context)) {
      return Semantics(
        label: widget.formattedText,
        excludeSemantics: true,
        child: Text(widget.formattedText, style: baseStyle, maxLines: 1),
      );
    }

    final chars = widget.formattedText.runes
        .map((r) => String.fromCharCode(r))
        .toList(growable: false);

    Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: List<Widget>.generate(chars.length, (index) {
        final ch = chars[index];
        final rightIndex = chars.length - 1 - index;

        if (!_isDigit(ch)) {
          return Text(ch, style: baseStyle, maxLines: 1);
        }

        final slotKey = ValueKey<String>('d_${rightIndex}_$ch');
        return ClipRect(
          child: AnimatedSwitcher(
            duration: widget.duration,
            switchInCurve: widget.curve,
            switchOutCurve: widget.curve,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            transitionBuilder: (child, animation) {
              final isEntering = child.key == slotKey;
              final dy = _isIncreasing ? 0.85 : -0.85;
              final begin = Offset(0, isEntering ? dy : -dy);
              return SlideTransition(
                position: Tween<Offset>(
                  begin: begin,
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Text(ch, key: slotKey, style: baseStyle, maxLines: 1),
          ),
        );
      }),
    );

    if (widget.enableFadeMask) {
      row = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.08, 0.92, 1.0],
        ).createShader(bounds),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: row,
        ),
      );
    }

    return Semantics(
      label: widget.formattedText,
      excludeSemantics: true,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 240),
        curve: MotionCurves.easeOutQuint,
        alignment: Alignment.centerLeft,
        child: row,
      ),
    );
  }
}
