import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/folio_motion.dart';
import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';

/// Semantic category for [FolioToast] pills.
enum FolioToastKind { success, error, warning, info }

/// Provides extra bottom clearance (e.g. `NavigationBar` + `CardDock`) so
/// floating [FolioToast] pills always hover cleanly above persistent chrome.
class FolioToastInsets extends InheritedWidget {
  const FolioToastInsets({
    super.key,
    required this.bottomChromeHeight,
    required super.child,
  });

  final double bottomChromeHeight;

  static double of(BuildContext context) {
    final widget =
        context.dependOnInheritedWidgetOfExactType<FolioToastInsets>();
    return widget?.bottomChromeHeight ?? 0.0;
  }

  static double read(BuildContext context) {
    final widget = context
        .getElementForInheritedWidgetOfExactType<FolioToastInsets>()
        ?.widget;
    if (widget is FolioToastInsets) return widget.bottomChromeHeight;
    return 0.0;
  }

  @override
  bool updateShouldNotify(covariant FolioToastInsets oldWidget) =>
      oldWidget.bottomChromeHeight != bottomChromeHeight;
}

class _ToastEntryData {
  _ToastEntryData({
    required this.id,
    required this.message,
    required this.kind,
    required this.duration,
    required this.bottomChrome,
    this.actionLabel,
    this.onAction,
  });

  final int id;
  final String message;
  final FolioToastKind kind;
  final Duration duration;
  final double bottomChrome;
  final String? actionLabel;
  final VoidCallback? onAction;
  bool dismissing = false;
}

class _OverlayToastController {
  _OverlayToastController({required this.overlay});

  final OverlayState overlay;
  final ValueNotifier<List<_ToastEntryData>> items =
      ValueNotifier<List<_ToastEntryData>>(const []);
  OverlayEntry? entry;

  void ensureInserted(VoidCallback onAllRemoved) {
    if (entry != null || !overlay.mounted) return;
    entry = OverlayEntry(
      builder: (_) => _FolioToastOverlayLayer(
        controller: this,
        onEmpty: () {
          remove();
          onAllRemoved();
        },
      ),
    );
    overlay.insert(entry!);
  }

  void push(_ToastEntryData data, VoidCallback onAllRemoved) {
    if (!overlay.mounted) return;
    ensureInserted(onAllRemoved);
    final current = List<_ToastEntryData>.from(items.value);
    current.insert(0, data);
    // Keep at most 3 visible simultaneously (Sonner-style deck).
    while (current.length > 3) {
      current.removeLast();
    }
    items.value = current;
  }

  void beginDismiss(int id) {
    final idx = items.value.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    if (items.value[idx].dismissing) return;
    items.value[idx].dismissing = true;
    items.value = List<_ToastEntryData>.from(items.value);
  }

  void finishDismiss(int id) {
    final next = items.value.where((e) => e.id != id).toList();
    items.value = next;
  }

  void clear() {
    items.value = const [];
    remove();
  }

  void remove() {
    entry?.remove();
    entry = null;
  }
}

/// Zero-dependency Sonner-style floating toast pill system powered by Flutter's
/// [Overlay] and Folio's shared spring motion tokens ([FolioMotion]).
abstract final class FolioToast {
  static int _nextId = 1;
  static final Map<OverlayState, _OverlayToastController> _controllers = {};

  static void success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double? bottomOffset,
  }) =>
      show(
        context,
        message: message,
        kind: FolioToastKind.success,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        bottomOffset: bottomOffset,
      );

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double? bottomOffset,
  }) =>
      show(
        context,
        message: message,
        kind: FolioToastKind.error,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        bottomOffset: bottomOffset,
      );

  static void warning(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double? bottomOffset,
  }) =>
      show(
        context,
        message: message,
        kind: FolioToastKind.warning,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        bottomOffset: bottomOffset,
      );

  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double? bottomOffset,
  }) =>
      show(
        context,
        message: message,
        kind: FolioToastKind.info,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        bottomOffset: bottomOffset,
      );

  static void show(
    BuildContext context, {
    required String message,
    FolioToastKind kind = FolioToastKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    double? bottomOffset,
  }) {
    if (!context.mounted) return;
    final overlay =
        Overlay.maybeOf(context, rootOverlay: true) ?? Overlay.maybeOf(context);
    if (overlay == null || !overlay.mounted) {
      // Graceful fallback when called outside an Overlay (e.g., isolated unit test).
      return;
    }

    switch (kind) {
      case FolioToastKind.success:
        HapticFeedback.lightImpact();
      case FolioToastKind.error:
      case FolioToastKind.warning:
        HapticFeedback.mediumImpact();
      case FolioToastKind.info:
        HapticFeedback.selectionClick();
    }

    final resolvedDuration = duration ??
        (actionLabel != null && onAction != null
            ? const Duration(milliseconds: 4500)
            : const Duration(milliseconds: 2800));
    final chrome = bottomOffset ?? FolioToastInsets.read(context);

    // Prune stale unmounted overlays.
    _controllers.removeWhere((key, value) => !key.mounted);

    final controller = _controllers.putIfAbsent(
      overlay,
      () => _OverlayToastController(overlay: overlay),
    );
    controller.push(
      _ToastEntryData(
        id: _nextId++,
        message: message,
        kind: kind,
        duration: resolvedDuration,
        bottomChrome: chrome,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      () => _controllers.remove(overlay),
    );
  }

  /// Dismisses all currently visible toasts cleanly.
  static void dismissAll() {
    for (final ctrl in _controllers.values.toList()) {
      ctrl.clear();
    }
    _controllers.clear();
  }
}

class _FolioToastOverlayLayer extends StatelessWidget {
  const _FolioToastOverlayLayer({
    required this.controller,
    required this.onEmpty,
  });

  final _OverlayToastController controller;
  final VoidCallback onEmpty;

  @override
  Widget build(BuildContext context) {
    final viewPaddingBottom = MediaQuery.viewPaddingOf(context).bottom;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return ValueListenableBuilder<List<_ToastEntryData>>(
      valueListenable: controller.items,
      builder: (context, list, _) {
        if (list.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (controller.items.value.isEmpty) onEmpty();
          });
          return const SizedBox.shrink();
        }

        final frontChrome = list.first.bottomChrome;
        final bottomAnchor = viewInsetsBottom > 0
            ? viewInsetsBottom + FolioSpacing.sm
            : viewPaddingBottom + frontChrome + FolioSpacing.sm;

        return Positioned(
          left: FolioSpacing.md,
          right: FolioSpacing.md,
          bottom: bottomAnchor,
          child: SafeArea(
            top: false,
            bottom: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Render oldest first so newest toast (index 0) sits on top.
                    for (int i = list.length - 1; i >= 0; i--)
                      _FolioToastPill(
                        key: ValueKey('folio_toast_${list[i].id}'),
                        data: list[i],
                        stackIndex: i,
                        onDismissRequested: () =>
                            controller.beginDismiss(list[i].id),
                        onDismissed: () =>
                            controller.finishDismiss(list[i].id),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FolioToastPill extends StatefulWidget {
  const _FolioToastPill({
    super.key,
    required this.data,
    required this.stackIndex,
    required this.onDismissRequested,
    required this.onDismissed,
  });

  final _ToastEntryData data;
  final int stackIndex;
  final VoidCallback onDismissRequested;
  final VoidCallback onDismissed;

  @override
  State<_FolioToastPill> createState() => _FolioToastPillState();
}

class _FolioToastPillState extends State<_FolioToastPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterExitCtrl;
  Timer? _autoDismissTimer;
  DateTime? _timerStartedAt;
  Duration _remainingDuration = Duration.zero;
  double _dragDx = 0.0;
  double _dragDy = 0.0;
  bool _holding = false;
  bool _exiting = false;
  bool _startedEnter = false;

  @override
  void initState() {
    super.initState();
    _enterExitCtrl = AnimationController(
      vsync: this,
      value: 0.0,
      lowerBound: 0.0,
      upperBound: 1.2,
    );
    _remainingDuration = widget.data.duration;
    _startAutoDismissTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startedEnter) {
      _startedEnter = true;
      if (MediaQuery.disableAnimationsOf(context)) {
        _enterExitCtrl.value = 1.0;
      } else {
        _enterExitCtrl.animateWith(
          SpringSimulation(FolioMotion.spring, 0.0, 1.0, 0.0),
        );
      }
    }
  }

  @override
  void didUpdateWidget(covariant _FolioToastPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data.dismissing && !_exiting) {
      _runExit();
    }
  }

  void _startAutoDismissTimer() {
    _autoDismissTimer?.cancel();
    if (_exiting || _remainingDuration <= Duration.zero) return;
    _timerStartedAt = DateTime.now();
    _autoDismissTimer = Timer(_remainingDuration, () {
      if (mounted && !_holding && !_exiting) {
        widget.onDismissRequested();
        _runExit();
      }
    });
  }

  void _pauseTimer() {
    if (_holding || _exiting) return;
    _holding = true;
    _autoDismissTimer?.cancel();
    if (_timerStartedAt != null) {
      final elapsed = DateTime.now().difference(_timerStartedAt!);
      final next = _remainingDuration - elapsed;
      _remainingDuration =
          next > const Duration(milliseconds: 600)
              ? next
              : const Duration(milliseconds: 600);
    }
  }

  void _resumeTimer() {
    if (!_holding || _exiting) return;
    _holding = false;
    _startAutoDismissTimer();
  }

  Future<void> _runExit() async {
    if (_exiting) return;
    _exiting = true;
    _autoDismissTimer?.cancel();

    if (MediaQuery.disableAnimationsOf(context)) {
      if (mounted) widget.onDismissed();
      return;
    }

    await _enterExitCtrl.animateTo(
      0.0,
      duration: FolioMotion.toastExitDuration,
      curve: FolioMotion.toastExitCurve,
    );
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _enterExitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final isDark = context.isDark;
    final (accent, icon) = switch (widget.data.kind) {
      FolioToastKind.success => (context.folioSuccess, LucideIcons.check),
      FolioToastKind.error => (context.folioError, LucideIcons.circleAlert),
      FolioToastKind.warning => (
          context.folioWarning,
          LucideIcons.triangleAlert,
        ),
      FolioToastKind.info => (context.folioAccent, LucideIcons.info),
    };

    final idx = widget.stackIndex;
    final tuckScale = (1.0 - idx * 0.06).clamp(0.86, 1.0);
    final tuckOffsetY = -idx * 10.0;
    final tuckOpacity = (1.0 - idx * 0.28).clamp(0.38, 1.0);

    final bgColor =
        isDark ? FolioSurfaces.darkSurface2 : FolioSurfaces.lightSurface1;
    final borderColor = FolioBorders.focusedOf(Theme.of(context).brightness);

    return AnimatedScale(
      scale: tuckScale,
      alignment: Alignment.bottomCenter,
      duration: disableAnim ? Duration.zero : FolioMotion.fast,
      curve: FolioMotion.easeOut,
      child: AnimatedOpacity(
        opacity: tuckOpacity,
        duration: disableAnim ? Duration.zero : FolioMotion.fast,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: tuckOffsetY),
          duration: disableAnim ? Duration.zero : FolioMotion.fast,
          curve: FolioMotion.easeOut,
          builder: (context, animatedTuckY, child) => Transform.translate(
            offset: Offset(_dragDx, animatedTuckY + _dragDy),
            child: child,
          ),
          child: AnimatedBuilder(
              animation: _enterExitCtrl,
              builder: (context, child) {
                final t = _enterExitCtrl.value.clamp(0.0, 1.12);
                final clampedFade = t.clamp(0.0, 1.0);
                final slideY = _exiting
                    ? 12.0 * (1.0 - clampedFade)
                    : 18.0 * (1.0 - t);
                final scale = 0.96 + (0.04 * t);
                final swipeFade =
                    (1.0 - (_dragDx.abs() / 220.0) - (_dragDy.clamp(0.0, 120.0) / 140.0))
                        .clamp(0.25, 1.0);

                return Opacity(
                  opacity: clampedFade * swipeFade,
                  child: Transform.translate(
                    offset: Offset(0, disableAnim ? 0.0 : slideY),
                    child: Transform.scale(
                      scale: disableAnim ? 1.0 : scale,
                      alignment: Alignment.bottomCenter,
                      child: child,
                    ),
                  ),
                );
              },
              child: Listener(
                onPointerDown: (_) => _pauseTimer(),
                onPointerUp: (_) => _resumeTimer(),
                onPointerCancel: (_) => _resumeTimer(),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) {
                    setState(() => _dragDx += details.delta.dx);
                  },
                  onHorizontalDragEnd: (details) {
                    final vx = details.primaryVelocity ?? 0;
                    if (_dragDx.abs() > 56 || vx.abs() > 380) {
                      widget.onDismissRequested();
                      _runExit();
                    } else {
                      setState(() => _dragDx = 0.0);
                    }
                  },
                  onVerticalDragUpdate: (details) {
                    if (details.delta.dy > 0 || _dragDy > 0) {
                      setState(() {
                        _dragDy = (_dragDy + details.delta.dy).clamp(0.0, 96.0);
                      });
                    }
                  },
                  onVerticalDragEnd: (details) {
                    final vy = details.primaryVelocity ?? 0;
                    if (_dragDy > 28 || vy > 320) {
                      widget.onDismissRequested();
                      _runExit();
                    } else {
                      setState(() => _dragDy = 0.0);
                    }
                  },
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(
                        FolioSpacing.sm,
                        FolioSpacing.xs + 2,
                        FolioSpacing.sm,
                        FolioSpacing.xs + 2,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(FolioRadius.md),
                        border: Border.all(
                          color: borderColor,
                          width: FolioBorders.hairline,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.55 : 0.14,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                            spreadRadius: -4,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 15, color: accent),
                          ),
                          const SizedBox(width: FolioSpacing.sm),
                          Flexible(
                            child: Text(
                              widget.data.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: FolioTypography.fontFamily,
                                color: context.folioTextPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                              ),
                            ),
                          ),
                          if (widget.data.actionLabel != null &&
                              widget.data.onAction != null) ...[
                            const SizedBox(width: FolioSpacing.xs),
                            TextButton(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                final cb = widget.data.onAction;
                                widget.onDismissRequested();
                                _runExit();
                                cb?.call();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: context.folioAccent,
                                backgroundColor:
                                    context.folioAccent.withValues(alpha: 0.12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: FolioSpacing.sm,
                                  vertical: FolioSpacing.xxs,
                                ),
                                minimumSize: const Size(0, 28),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(FolioRadius.pill),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: FolioTypography.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: Text(widget.data.actionLabel!),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    );
  }
}
