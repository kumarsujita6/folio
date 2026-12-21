import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';

/// Animation state machine for Folio's Samsung Wallet-style interactive
/// cascade card stack.
enum WalletDeckPhase {
  entryReveal,
  focused,
  draggingToExpand,
  expandedStack,
  collapsingToFocus,
}

/// Manages drag progress (`0.0` focused -> `1.0` expanded), physics-driven
/// `SpringSimulation` snaps, Stage A angled entry reveal, Stage C cascade
/// fan-out, and Stage D tight deck compression + collapse.
class WalletDeckController extends ChangeNotifier {
  WalletDeckController({required TickerProvider vsync}) {
    _dragCtrl = AnimationController.unbounded(vsync: vsync, value: 0.0)
      ..addListener(_notify);
    _entryCtrl = AnimationController(
      vsync: vsync,
      duration: FolioMotion.entryDuration,
      value: 0.0,
    )..addListener(_notify);
    _cascadeCtrl = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 460),
      value: 0.0,
    )..addListener(_notify);
    _collapseCtrl = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 440),
      value: 0.0,
    )..addListener(_notify);
  }

  static const double pullDistanceDp = 110.0;
  static const double commitThreshold = 0.45;
  static const double commitVelocityPx = 500.0;

  late final AnimationController _dragCtrl;
  late final AnimationController _entryCtrl;
  late final AnimationController _cascadeCtrl;
  late final AnimationController _collapseCtrl;

  WalletDeckPhase _phase = WalletDeckPhase.focused;
  bool _crossedThreshold = false;
  bool _hasPlayedInitialEntry = false;
  bool _disposed = false;
  int? _collapsingFrontCardId;

  WalletDeckPhase get phase => _phase;
  bool get isOverlayVisible =>
      _phase == WalletDeckPhase.expandedStack ||
      _phase == WalletDeckPhase.collapsingToFocus;
  bool get isExpanded => _phase == WalletDeckPhase.expandedStack;
  bool get isDragging => _phase == WalletDeckPhase.draggingToExpand;
  bool get hasPlayedInitialEntry => _hasPlayedInitialEntry;
  int? get collapsingFrontCardId => _collapsingFrontCardId;

  /// `0.0` when focused hero, `1.0` when committed to expanded cascade stack.
  double get dragProgress => _dragCtrl.value.clamp(0.0, 1.0);

  /// Normalized chrome opacity (`1.0` focused, fades smoothly to `0.0` over
  /// `dragProgress` `0.0 -> 0.35`).
  double get chromeOpacity {
    if (_phase == WalletDeckPhase.expandedStack) return 0.0;
    if (_phase == WalletDeckPhase.collapsingToFocus) {
      // Fade chrome back in cleanly during phase 2 (0.55 -> 1.0).
      return ((collapseProgress - 0.50) / 0.50).clamp(0.0, 1.0);
    }
    return (1.0 - (dragProgress / 0.35)).clamp(0.0, 1.0);
  }

  /// Tray collapse amount (`0.0` fully unfolded, `1.0` tucked behind hero card).
  double get trayCollapse {
    if (_phase == WalletDeckPhase.entryReveal) {
      // Unfold smoothly once hero entry crosses 75% progress.
      return (1.0 - ((entryProgress - 0.72) / 0.28)).clamp(0.0, 1.0);
    }
    if (_phase == WalletDeckPhase.expandedStack) return 1.0;
    if (_phase == WalletDeckPhase.collapsingToFocus) {
      return (1.0 - ((collapseProgress - 0.65) / 0.35)).clamp(0.0, 1.0);
    }
    return (dragProgress / 0.35).clamp(0.0, 1.0);
  }

  /// Backdrop dim progress (`0.0` hidden, `1.0` full pitch-black / soft-dimmed).
  double get backdropOpacity {
    if (_phase == WalletDeckPhase.expandedStack) return 1.0;
    if (_phase == WalletDeckPhase.collapsingToFocus) {
      return (1.0 - ((collapseProgress - 0.45) / 0.55)).clamp(0.0, 1.0);
    }
    return (dragProgress / 0.65).clamp(0.0, 1.0);
  }

  double get entryProgress => _entryCtrl.value.clamp(0.0, 1.0);
  double get cascadeProgress => _cascadeCtrl.value.clamp(0.0, 1.0);
  double get collapseProgress => _collapseCtrl.value.clamp(0.0, 1.0);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Stage A: Angled hero card entry (`+140dp -> 0`, `-22deg -> 0`, `0.88 -> 1`).
  void triggerEntryReveal({bool disableAnimations = false}) {
    if (_phase == WalletDeckPhase.expandedStack ||
        _phase == WalletDeckPhase.collapsingToFocus) {
      return;
    }
    _hasPlayedInitialEntry = true;
    if (disableAnimations) {
      _entryCtrl.value = 1.0;
      _phase = WalletDeckPhase.focused;
      _notify();
      return;
    }
    _phase = WalletDeckPhase.entryReveal;
    _entryCtrl.value = 0.0;
    _notify();
    _entryCtrl.forward(from: 0.0).whenComplete(() {
      if (!_disposed && _phase == WalletDeckPhase.entryReveal) {
        _phase = WalletDeckPhase.focused;
        _notify();
      }
    });
  }

  void ensureEntryCompleted() {
    if (!_hasPlayedInitialEntry) {
      _hasPlayedInitialEntry = true;
      _entryCtrl.value = 1.0;
    }
  }

  // --- Stage B: 1:1 Interactive Pull-Down ---

  void startDrag() {
    if (isOverlayVisible) return;
    _dragCtrl.stop();
    _crossedThreshold = false;
    _phase = WalletDeckPhase.draggingToExpand;
    _notify();
  }

  void updateDrag(double cumulativeDownwardDy) {
    if (_phase != WalletDeckPhase.draggingToExpand) return;
    final next = (cumulativeDownwardDy / pullDistanceDp).clamp(0.0, 1.15);
    _dragCtrl.value = next;
    if (!_crossedThreshold && next >= commitThreshold) {
      _crossedThreshold = true;
      HapticFeedback.selectionClick();
    } else if (_crossedThreshold && next < commitThreshold * 0.85) {
      _crossedThreshold = false;
    }
  }

  void endDrag(
    double velocityY, {
    bool disableAnimations = false,
  }) {
    if (_phase != WalletDeckPhase.draggingToExpand) return;
    final shouldExpand =
        _dragCtrl.value >= commitThreshold || velocityY > commitVelocityPx;
    if (shouldExpand) {
      if (!_crossedThreshold) {
        HapticFeedback.selectionClick();
      }
      openExpandedStack(disableAnimations: disableAnimations);
    } else {
      _springBackToFocused(velocityY, disableAnimations: disableAnimations);
    }
  }

  void _springBackToFocused(
    double velocityY, {
    bool disableAnimations = false,
  }) {
    if (disableAnimations) {
      _dragCtrl.value = 0.0;
      _phase = WalletDeckPhase.focused;
      _notify();
      return;
    }
    final sim = SpringSimulation(
      FolioMotion.cascadeSpring,
      _dragCtrl.value,
      0.0,
      velocityY / pullDistanceDp,
    );
    _dragCtrl.animateWith(sim).whenComplete(() {
      if (!_disposed && _phase == WalletDeckPhase.draggingToExpand) {
        _dragCtrl.value = 0.0;
        _phase = WalletDeckPhase.focused;
        _notify();
      }
    });
  }

  /// Stage C: Opens the full-screen vertical cascade stack (also used by 1-tap
  /// peeking-edge / "All Cards (N)" triggers).
  void openExpandedStack({bool disableAnimations = false}) {
    _dragCtrl.stop();
    _collapseCtrl.stop();
    _collapsingFrontCardId = null;
    _dragCtrl.value = 1.0;
    _phase = WalletDeckPhase.expandedStack;
    if (disableAnimations) {
      _cascadeCtrl.value = 1.0;
      _notify();
      return;
    }
    _cascadeCtrl.value = 0.0;
    _notify();
    _cascadeCtrl.forward(from: 0.0).whenComplete(() {
      if (!_disposed && _phase == WalletDeckPhase.expandedStack) {
        HapticFeedback.lightImpact();
      }
    });
  }

  /// Stage D: Tight deck compression (`0.0 -> 0.55`) followed by edge tuck and
  /// hero spring settle (`0.55 -> 1.0`).
  Future<void> collapseWithSelection({
    required int? selectedCardId,
    required VoidCallback onPromote,
    bool disableAnimations = false,
  }) async {
    if (!isOverlayVisible && _phase != WalletDeckPhase.draggingToExpand) return;
    if (_phase == WalletDeckPhase.collapsingToFocus) return;

    _collapsingFrontCardId = selectedCardId;
    onPromote();

    if (disableAnimations) {
      _dragCtrl.value = 0.0;
      _cascadeCtrl.value = 0.0;
      _collapseCtrl.value = 0.0;
      _collapsingFrontCardId = null;
      _phase = WalletDeckPhase.focused;
      _notify();
      return;
    }

    _phase = WalletDeckPhase.collapsingToFocus;
    _collapseCtrl.value = 0.0;
    _notify();
    await _collapseCtrl.forward(from: 0.0);
    if (_disposed) return;

    _dragCtrl.value = 0.0;
    _cascadeCtrl.value = 0.0;
    _collapseCtrl.value = 0.0;
    _collapsingFrontCardId = null;
    _phase = WalletDeckPhase.focused;
    HapticFeedback.mediumImpact();
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _dragCtrl.dispose();
    _entryCtrl.dispose();
    _cascadeCtrl.dispose();
    _collapseCtrl.dispose();
    super.dispose();
  }
}
