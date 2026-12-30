import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:material_ui/material_ui.dart';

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

/// Fixed shell inset includes the dock and its bottom safe margin.
class FolioFloatingDock extends StatelessWidget {
  const FolioFloatingDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FolioDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double dockHeight = 68.0;
  static const double bottomMargin = 14.0;
  static const double horizontalMargin = 12.0;
  static const double totalChromeHeight = dockHeight + bottomMargin + 10.0;

  /// Bottom scroll padding so list content glides cleanly behind the dock
  /// and scrolls completely above it.
  static double scrollBottomPadding(BuildContext context) {
    return totalChromeHeight +
        FolioSpacing.md +
        MediaQuery.viewPaddingOf(context).bottom;
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: PoppedBottomDock(
        selectedIndex: selectedIndex,
        onChanged: onSelected,
        accentColor: context.folioAccent,
        backgroundColor: context.folioDock,
        borderColor: context.isDark
            ? Colors.white.withValues(alpha: .10)
            : context.folioBorder,
        inactiveColor: context.isDark
            ? Colors.white.withValues(alpha: .72)
            : FolioColors.lightTextPrimary.withValues(alpha: .58),
        items: [
          for (final (i, item) in items.indexed)
            PoppedDockItem(
              tabKey: ValueKey('dock_tab_$i'),
              label: item.label,
              icon: item.icon,
              activeIcon: item.activeIcon,
              badge: item.badgeCount == 0
                  ? null
                  : Semantics(
                      label: '${item.badgeCount} unpaid',
                      excludeSemantics: true,
                      child: Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.folioTextPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          item.badgeCount > 9 ? '9+' : '${item.badgeCount}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: context.folioDock,
                          ).tabular,
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
