import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Adds subtle 3D gyroscope perspective tilt and a one-shot metallic shimmer
/// sweep on selection. Strictly passive (no gesture detectors) so vertical
/// scrolling inside parent scroll views always works smoothly.
class TiltCardWrapper extends StatefulWidget {
  const TiltCardWrapper({
    super.key,
    required this.builder,
    this.enabled = true,
    this.maxAngleRad = 0.08,
    this.triggerShimmer = false,
  });

  final Widget Function(BuildContext context, double tiltX, double tiltY)
  builder;
  final bool enabled;
  final double maxAngleRad;
  final bool triggerShimmer;

  @override
  State<TiltCardWrapper> createState() => _TiltCardWrapperState();
}

class _TiltCardWrapperState extends State<TiltCardWrapper>
    with SingleTickerProviderStateMixin {
  StreamSubscription<GyroscopeEvent>? _subscription;
  AnimationController? _shimmerCtrl;
  double _targetX = 0.0;
  double _targetY = 0.0;
  double _tiltX = 0.0;
  double _tiltY = 0.0;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.triggerShimmer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !MediaQuery.disableAnimationsOf(context)) {
          _shimmerCtrl?.forward(from: 0);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _detachSensor();
      _shimmerCtrl?.stop();
    } else {
      _attachSensor();
    }
  }

  @override
  void didUpdateWidget(covariant TiltCardWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      if (widget.enabled) {
        _attachSensor();
      } else {
        _detachSensor();
        setState(() {
          _tiltX = 0;
          _tiltY = 0;
        });
      }
    }
    if (widget.triggerShimmer && !oldWidget.triggerShimmer) {
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shimmerCtrl?.forward(from: 0);
      }
    }
  }

  void _attachSensor() {
    if (!widget.enabled ||
        _subscription != null ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      _subscription =
          gyroscopeEventStream(
            samplingPeriod: SensorInterval.uiInterval,
          ).listen(
            (event) {
              if (!mounted) return;
              _targetX = (_targetX * 0.86 + event.y * 0.14).clamp(-1.0, 1.0);
              _targetY = (_targetY * 0.86 + event.x * 0.14).clamp(-1.0, 1.0);
              final nextX = _tiltX + (_targetX - _tiltX) * 0.35;
              final nextY = _tiltY + (_targetY - _tiltY) * 0.35;
              if ((nextX - _tiltX).abs() > 0.004 ||
                  (nextY - _tiltY).abs() > 0.004) {
                setState(() {
                  _tiltX = nextX;
                  _tiltY = nextY;
                });
              }
            },
            onError: (_) => _detachSensor(),
            cancelOnError: true,
          );
    } catch (_) {
      // Gracefully stay flat when platform sensors are absent.
    }
  }

  void _detachSensor() {
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  void dispose() {
    _detachSensor();
    _shimmerCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final anim = _shimmerCtrl;
    return AnimatedBuilder(
      animation: anim ?? const AlwaysStoppedAnimation(0.0),
      builder: (context, _) {
        final shimmerVal = (anim != null && anim.isAnimating && !disableAnim)
            ? (Curves.easeInOut.transform(anim.value) * 2.0 - 1.0)
            : 0.0;
        final tx = disableAnim
            ? 0.0
            : (_tiltX + shimmerVal * 0.35).clamp(-1.0, 1.0);
        final ty = disableAnim ? 0.0 : _tiltY;

        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0012)
          ..rotateX(-ty * widget.maxAngleRad)
          ..rotateY(tx * widget.maxAngleRad);

        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: widget.builder(context, tx, ty),
        );
      },
    );
  }
}
