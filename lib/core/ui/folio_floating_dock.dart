import 'package:material_ui/material_ui.dart';

import '../motion/folio_tactile_ui.dart';
import '../theme/folio_colors.dart';

typedef FolioDockItem = TactileDockTab;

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

  static const double dockHeight = 70.0;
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
      child: TactilePoppedDock(
        selectedIndex: selectedIndex,
        onChanged: onSelected,
        tabs: items,
      ),
    );
  }
}
