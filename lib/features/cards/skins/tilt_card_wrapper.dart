import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Adds subtle 3D gyroscope perspective tilt and passes normalized tilt values
/// to [builder] for driving the dynamic metallic sheen. Gracefully disables
/// itself when gyroscope sensors are unavailable (e.g., emulators or tests).
class TiltCardWrapper extends StatefulWidget {
  const TiltCardWrapper({
    super.key,
    required this.builder,
    this.enabled = true,
    this.maxAngleRad = 0.085,
  });

  final Widget Function(BuildContext context, double tiltX, double tiltY)
      builder;
  final bool enabled;
  final double maxAngleRad;

  @override
  State<TiltCardWrapper> createState() => _TiltCardWrapperState();
}

class _TiltCardWrapperState extends State<TiltCardWrapper> {
  StreamSubscription<GyroscopeEvent>? _subscription;
  double _targetX = 0.0;
  double _targetY = 0.0;
  double _tiltX = 0.0;
  double _tiltY = 0.0;

  @override
  void initState() {
    super.initState();
    _attachSensor();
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
  }

  void _attachSensor() {
    if (!widget.enabled) return;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      _subscription = gyroscopeEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(
        (event) {
          if (!mounted) return;
          // Smooth leaky integrator for tactile, springy return-to-center feel.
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
        onError: (_) {
          // Device has no gyroscope â€” silently stay flat.
          _detachSensor();
        },
        cancelOnError: true,
      );
    } catch (_) {
      // Gracefully disable if platform channel is missing.
    }
  }

  void _detachSensor() {
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  void dispose() {
    _detachSensor();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(-_tiltY * widget.maxAngleRad)
      ..rotateY(_tiltX * widget.maxAngleRad);

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: widget.builder(context, _tiltX, _tiltY),
    );
  }
}
