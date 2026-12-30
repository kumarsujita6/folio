// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'curves.dart';
import 'number_flow.dart';
import 'springs.dart';

/// Displays a rolling currency amount with bold primary whole digits and
/// subtly muted fractional cents/paise (e.g., `₹24,850` + `.43`).
class SplitDecimalAmount extends StatelessWidget {
  const SplitDecimalAmount({
    super.key,
    required this.value,
    required this.wholeFormattedText,
    this.decimalText,
    this.wholeStyle,
    this.decimalStyle,
  });

  final num value;
  final String wholeFormattedText;
  final String? decimalText;
  final TextStyle? wholeStyle;
  final TextStyle? decimalStyle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedWhole = (wholeStyle ??
            const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ))
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    final resolvedDecimal = (decimalStyle ??
            resolvedWhole.copyWith(
              color: (resolvedWhole.color ??
                      (isDark ? Colors.white : const Color(0xFF141418)))
                  .withValues(alpha: 0.38),
              fontWeight: FontWeight.w600,
            ))
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          MotionNumberFlow(
            value: value,
            formattedText: wholeFormattedText,
            style: resolvedWhole,
          ),
          if (decimalText != null && decimalText!.isNotEmpty)
            Text(decimalText!, style: resolvedDecimal, maxLines: 1),
        ],
      ),
    );
  }
}

/// Squircle tactile quick-action tile (highlighted primary CTA or soft neutral
/// secondary action) with spring rebound.
class TactileActionTile extends StatelessWidget {
  const TactileActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
    this.surfaceColor,
    this.foregroundColor,
    this.accentColor = const Color(0xFFFF5A1F),
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;
  final Color? surfaceColor, foregroundColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = surfaceColor ??
        (isPrimary
            ? accentColor
            : (isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.black.withValues(alpha: 0.045)));
    final fg = foregroundColor ??
        (isPrimary
            ? Colors.white
            : (isDark ? Colors.white : const Color(0xFF141418)));

    return SpringPress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : isDark
                  ? null
                  : [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: .04),
                          blurRadius: 12,
                          offset: const Offset(0, 4))
                    ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 6),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

/// Navigation item model for [PoppedBottomDock].
@immutable
class PoppedDockItem {
  const PoppedDockItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badge,
    this.tabKey,
  });

  final IconData icon;
  final IconData? activeIcon;
  final Widget? badge;
  final Key? tabKey;
  final String label;
}

/// Clean rounded navigation dock where the active tab springs into an elevated
/// solid-accent circular badge while inactive tabs show crisp icon + label.
class PoppedBottomDock extends StatelessWidget {
  const PoppedBottomDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.accentColor = const Color(0xFFFF5A1F),
    this.backgroundColor,
    this.inactiveColor,
    this.borderColor,
  });

  final List<PoppedDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color accentColor;
  final Color? backgroundColor, inactiveColor, borderColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        backgroundColor ?? (isDark ? const Color(0xFF111116) : Colors.white);
    final inactiveColor = this.inactiveColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.56)
            : Colors.black.withValues(alpha: 0.52));
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final duration =
        disableAnim ? Duration.zero : const Duration(milliseconds: 280);

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor ??
              (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: List<Widget>.generate(items.length, (index) {
          final item = items[index];
          final isSelected = index == selectedIndex;
          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              label: item.label,
              child: GestureDetector(
                key: item.tabKey,
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (!isSelected) {
                    HapticFeedback.selectionClick();
                    onChanged(index);
                  }
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    AnimatedAlign(
                      duration: duration,
                      curve: MotionCurves.easeOutExpo,
                      alignment: isSelected
                          ? Alignment.center
                          : const Alignment(0, -0.58),
                      child: AnimatedContainer(
                        duration: duration,
                        curve: MotionCurves.easeOutExpo,
                        width: isSelected ? 44 : 28,
                        height: isSelected ? 44 : 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? accentColor : Colors.transparent,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: accentColor.withValues(alpha: 0.36),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          isSelected
                              ? (item.activeIcon ?? item.icon)
                              : item.icon,
                          size: isSelected ? 22 : 20,
                          color: isSelected ? Colors.white : inactiveColor,
                        ),
                      ),
                    ),
                    if (item.badge != null)
                      PositionedDirectional(
                          end: -1, top: -4, child: item.badge!),
                    Align(
                      alignment: const Alignment(0, 0.84),
                      child: AnimatedOpacity(
                        duration: duration,
                        curve: MotionCurves.easeOutExpo,
                        opacity: isSelected ? 0.0 : 1.0,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: inactiveColor,
                          ),
                        ),
                      ),
                    ),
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
