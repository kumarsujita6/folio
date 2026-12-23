import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/folio_motion.dart';
import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';

/// Sleek frosted circular icon button (40x40dp by default) with BackdropFilter
/// blur, hairline border, and [FolioBubbleTap] spring rebound.
class FolioGlassIconButton extends StatelessWidget {
  const FolioGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40.0,
    this.iconSize = 18.0,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final button = FolioBubbleTap(
      enabled: onPressed != null,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed == null
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      onPressed!();
                    },
              customBorder: const CircleBorder(),
              child: Ink(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.folioGlass,
                  border: Border.all(
                    color: isDark
                        ? FolioBorders.darkGlass
                        : FolioBorders.lightGlass,
                    width: FolioBorders.hairline,
                  ),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: iconColor ?? context.folioTextPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Compact frosted glass stadium pill with optional leading icon, blur, and
/// crisp hairline border.
class FolioGlassPill extends StatelessWidget {
  const FolioGlassPill({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(
      horizontal: FolioSpacing.sm,
      vertical: FolioSpacing.xs - 2,
    ),
    this.height,
    this.blur = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double? height;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final pillBody = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        borderRadius: BorderRadius.circular(FolioRadius.pill),
        child: Ink(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: context.folioGlass,
            borderRadius: BorderRadius.circular(FolioRadius.pill),
            border: Border.all(
              color: context.folioGlassBorder,
              width: FolioBorders.hairline,
            ),
          ),
          child: child,
        ),
      ),
    );

    final wrapped = blur
        ? ClipRRect(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: pillBody,
            ),
          )
        : pillBody;

    return onTap == null ? wrapped : FolioBubbleTap(child: wrapped);
  }
}
