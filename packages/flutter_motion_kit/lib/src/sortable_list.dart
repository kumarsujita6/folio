// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'curves.dart';

/// Drag-to-reorder list with lift scale, accent rim highlight, and haptic feedback.
///
/// Wrap each item's drag handle in [ReorderableDragStartListener] or
/// [ReorderableDelayedDragStartListener]. The [onReorder] callback receives the
/// already-adjusted insertion index after accounting for removal. Proxy lift
/// decoration is disabled when `MediaQuery.disableAnimationsOf(context)` is `true`.
class SortableList<T> extends StatelessWidget {
  const SortableList({
    super.key,
    required this.items,
    required this.itemKey,
    required this.itemBuilder,
    required this.onReorder,
    this.padding,
    this.accentBorderColor = const Color(0xFFE8C97A),
    this.shrinkWrap = false,
    this.physics,
  });

  /// Ordered backing items rendered by the list.
  final List<T> items;

  /// Returns a stable [Key] uniquely identifying each item.
  final Key Function(T item) itemKey;

  /// Builds the row widget for an item at `index`.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Called with `(oldIndex, newIndex)` using the adjusted post-removal index.
  final void Function(int oldIndex, int newIndex) onReorder;

  /// Optional list padding forwarded to [ReorderableListView.builder].
  final EdgeInsets? padding;

  /// Border highlight color applied to the lifted drag proxy.
  final Color accentBorderColor;

  /// Whether the list sizes itself to its children.
  final bool shrinkWrap;

  /// Optional scroll physics for the list view.
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ReorderableListView.builder(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      buildDefaultDragHandles: false,
      itemCount: items.length,
      onReorderStart: (_) => HapticFeedback.mediumImpact(),
      // ignore: deprecated_member_use
      onReorder: (oldIndex, newIndex) {
        HapticFeedback.selectionClick();
        final adjusted = newIndex > oldIndex ? newIndex - 1 : newIndex;
        onReorder(oldIndex, adjusted);
      },
      proxyDecorator: (child, index, animation) {
        if (disableAnim) return child;
        return AnimatedBuilder(
          animation: animation,
          builder: (context, inner) {
            final t = MotionCurves.easeOutQuint.transform(animation.value);
            return Transform.scale(
              scale: 1.0 + (0.025 * t),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: accentBorderColor.withValues(alpha: 0.55 * t),
                    width: 1.25,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: (isDark ? 0.55 : 0.16) * t),
                      blurRadius: 24 * t,
                      offset: Offset(0, 12 * t),
                    ),
                  ],
                ),
                child: inner,
              ),
            );
          },
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final item = items[index];
        return KeyedSubtree(
          key: itemKey(item),
          child: itemBuilder(context, item, index),
        );
      },
    );
  }
}
