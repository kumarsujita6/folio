// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'springs.dart';

/// Soft-tile numeric and optional math-operator keypad with spring press
/// rebound and tactile haptics for fast payment or budget entry.
class TactileNumericKeypad extends StatelessWidget {
  const TactileNumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onDecimal,
    this.onOperator,
    this.showOperators = true,
    this.accentColor = const Color(0xFFFF5A1F),
    this.keyHeight = 52.0,
    this.spacing = 10.0,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onDecimal;
  final ValueChanged<String>? onOperator;
  final bool showOperators;
  final Color accentColor;
  final double keyHeight;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final keyFill = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);
    final opFill = accentColor.withValues(alpha: isDark ? 0.16 : 0.12);
    final textColor = isDark ? Colors.white : const Color(0xFF141418);

    Widget buildKey({
      required Widget child,
      required VoidCallback onTap,
      required Color fill,
      double height = 52.0,
      String? semanticsLabel,
    }) {
      return Expanded(
        child: Semantics(
          button: true,
          label: semanticsLabel,
          child: SpringPress(
            pressedScale: 0.93,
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

    Widget digitRow(List<String> keys) {
      return Row(
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            buildKey(
              fill: keyFill,
              height: keyHeight,
              semanticsLabel: keys[i],
              onTap: () => onDigit(keys[i]),
              child: Text(
                keys[i],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ],
      );
    }

    const operators = ['+', '-', '\u00D7', '\u00F7'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showOperators && onOperator != null) ...[
          Row(
            children: [
              for (var i = 0; i < operators.length; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                buildKey(
                  fill: opFill,
                  height: 38,
                  semanticsLabel: operators[i],
                  onTap: () => onOperator!(operators[i]),
                  child: Text(
                    operators[i],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: spacing),
        ],
        digitRow(const ['1', '2', '3']),
        SizedBox(height: spacing),
        digitRow(const ['4', '5', '6']),
        SizedBox(height: spacing),
        digitRow(const ['7', '8', '9']),
        SizedBox(height: spacing),
        Row(
          children: [
            buildKey(
              fill: keyFill,
              height: keyHeight,
              semanticsLabel: 'Decimal point',
              onTap: () {
                if (onDecimal != null) {
                  onDecimal!();
                } else {
                  HapticFeedback.selectionClick();
                }
              },
              child: Text(
                '.',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
            SizedBox(width: spacing),
            buildKey(
              fill: keyFill,
              height: keyHeight,
              semanticsLabel: '0',
              onTap: () => onDigit('0'),
              child: Text(
                '0',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            SizedBox(width: spacing),
            buildKey(
              fill: keyFill,
              height: keyHeight,
              semanticsLabel: 'Backspace',
              onTap: onBackspace,
              child: Icon(
                Icons.backspace_outlined,
                size: 20,
                color: textColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
