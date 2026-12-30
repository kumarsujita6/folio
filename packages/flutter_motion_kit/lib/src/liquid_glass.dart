import 'dart:ui' show ImageFilter;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Translucent frosted glass surface with a cached [ImageFilter] blur,
/// dual-bevel specular rim, optional prismatic edge refraction, and pointer glare.
///
/// The [ImageFilter.blur] instance is cached in state and recreated only when
/// [blurSigma] changes. When rendering multiple sibling glass surfaces over the
/// same backdrop, wrap them in a [BackdropGroup] and set [grouped] to `true`
/// so Flutter can share a single backdrop blur pass.
///
/// Interactive glare uses a non-blocking [Listener] and [MouseRegion] so parent
/// scrolling, dragging, and tap gestures continue uninterrupted, and is
/// automatically suppressed when `MediaQuery.disableAnimationsOf(context)` is
/// `true`.
class LiquidGlassSurface extends StatefulWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blurSigma = 22.0,
    this.grouped = false,
    this.padding,
    this.tintColor,
    this.tintOpacity,
    this.borderColor,
    this.borderWidth = 1.15,
    this.chromaticEdge = true,
    this.interactiveGlare = true,
    this.shadows,
  });

  /// Content displayed inside the glass surface.
  final Widget child;

  /// Corner radius applied to the backdrop clip, fill, rim, and shadows.
  final BorderRadius borderRadius;

  /// Gaussian blur sigma applied on both axes.
  final double blurSigma;

  /// Set `true` inside a [BackdropGroup] to batch blur work across siblings.
  final bool grouped;

  /// Optional padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Optional base surface tint overriding the default light/dark glass hue.
  ///
  /// When [tintOpacity] is also provided, it overrides this color's alpha.
  final Color? tintColor;

  /// Opacity applied to the glass body tint.
  ///
  /// Defaults to `0.18` in dark mode and `0.28` in light mode so underlying
  /// color and geometry refract visibly through the blur.
  final double? tintOpacity;

  /// Optional top-left rim highlight color overriding the theme default.
  final Color? borderColor;

  /// Stroke width of the outer specular rim highlight.
  final double borderWidth;

  /// Whether to layer a subtle cyan/champagne/violet micro-refraction along the rim.
  final bool chromaticEdge;

  /// Whether hovering or dragging glides a soft specular sheen across the glass.
  final bool interactiveGlare;

  /// Elevation shadows rendered beneath the glass panel.
  ///
  /// Defaults to a soft floating shadow tuned for the active theme brightness.
  final List<BoxShadow>? shadows;

  @override
  State<LiquidGlassSurface> createState() => _LiquidGlassSurfaceState();
}

class _LiquidGlassSurfaceState extends State<LiquidGlassSurface>
    with SingleTickerProviderStateMixin {
  late ImageFilter _filter;
  late final AnimationController _glareIntensity;
  Offset? _pointer;

  @override
  void initState() {
    super.initState();
    _filter = _createFilter(widget.blurSigma);
    _glareIntensity = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  ImageFilter _createFilter(double sigma) {
    final safeSigma = sigma.clamp(0.0, 100.0);
    return ImageFilter.blur(sigmaX: safeSigma, sigmaY: safeSigma);
  }

  @override
  void didUpdateWidget(covariant LiquidGlassSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blurSigma != widget.blurSigma) {
      _filter = _createFilter(widget.blurSigma);
    }
    if (oldWidget.interactiveGlare && !widget.interactiveGlare) {
      _glareIntensity.value = 0.0;
      _pointer = null;
    }
  }

  @override
  void dispose() {
    _glareIntensity.dispose();
    super.dispose();
  }

  void _updatePointer(Offset localPos) {
    if (!widget.interactiveGlare || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    setState(() => _pointer = localPos);
    if (_glareIntensity.value < 1.0) {
      _glareIntensity.forward();
    }
  }

  void _clearPointer() {
    if (!widget.interactiveGlare) return;
    _glareIntensity.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final defaultAlpha = isDark ? 0.18 : 0.28;
    final resolvedAlpha = (widget.tintOpacity ?? defaultAlpha).clamp(0.0, 1.0);

    final Color fill;
    if (widget.tintColor != null) {
      fill = widget.tintOpacity != null
          ? widget.tintColor!.withValues(alpha: resolvedAlpha)
          : widget.tintColor!;
    } else {
      fill = (isDark ? const Color(0xFF101218) : Colors.white)
          .withValues(alpha: resolvedAlpha);
    }

    final rimHighlight = widget.borderColor ??
        Colors.white.withValues(alpha: isDark ? 0.45 : 0.75);
    final rimMid = Colors.white.withValues(alpha: isDark ? 0.08 : 0.24);
    final rimShadow = Colors.white.withValues(alpha: isDark ? 0.20 : 0.42);

    final effectiveShadows = widget.shadows ??
        (isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.42),
                  blurRadius: 32,
                  spreadRadius: -4,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF0F1117).withValues(alpha: 0.12),
                  blurRadius: 30,
                  spreadRadius: -6,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: const Color(0xFF0F1117).withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]);

    final body = CustomPaint(
      painter: _GlassBodyPainter(
        borderRadius: widget.borderRadius,
        fillColor: fill,
        isDark: isDark,
      ),
      child: Padding(
        padding: widget.padding ?? EdgeInsets.zero,
        child: widget.child,
      ),
    );

    final Widget blurred = widget.blurSigma <= 0.01
        ? body
        : widget.grouped
            ? BackdropFilter.grouped(filter: _filter, child: body)
            : BackdropFilter(filter: _filter, child: body);

    final enableGlare = widget.interactiveGlare && !disableAnimations;

    final Widget glassContent = ClipRRect(
      borderRadius: widget.borderRadius,
      child: AnimatedBuilder(
        animation: _glareIntensity,
        builder: (context, child) {
          return CustomPaint(
            foregroundPainter: _LiquidGlassRimPainter(
              borderRadius: widget.borderRadius,
              strokeWidth: widget.borderWidth,
              topColor: rimHighlight,
              midColor: rimMid,
              bottomColor: rimShadow,
              isDark: isDark,
              chromaticEdge: widget.chromaticEdge,
              glareCenter: enableGlare ? _pointer : null,
              glareIntensity: enableGlare ? _glareIntensity.value : 0.0,
            ),
            child: child,
          );
        },
        child: blurred,
      ),
    );

    final Widget wrapped = enableGlare
        ? MouseRegion(
            onHover: (event) => _updatePointer(event.localPosition),
            onExit: (_) => _clearPointer(),
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (event) => _updatePointer(event.localPosition),
              onPointerMove: (event) => _updatePointer(event.localPosition),
              onPointerUp: (_) => _clearPointer(),
              onPointerCancel: (_) => _clearPointer(),
              child: glassContent,
            ),
          )
        : glassContent;

    if (effectiveShadows.isEmpty) {
      return wrapped;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: effectiveShadows,
      ),
      child: wrapped,
    );
  }
}

class _GlassBodyPainter extends CustomPainter {
  const _GlassBodyPainter({
    required this.borderRadius,
    required this.fillColor,
    required this.isDark,
  });

  final BorderRadius borderRadius;
  final Color fillColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);

    // Base translucent glass tint.
    canvas.drawRRect(rrect, Paint()..color = fillColor);

    // Subtle diagonal volume gradient mimicking light passing through glass.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withValues(alpha: 0.16),
                  Colors.white.withValues(alpha: 0.03),
                  Colors.white.withValues(alpha: 0.01),
                  Colors.white.withValues(alpha: 0.07),
                ]
              : [
                  Colors.white.withValues(alpha: 0.56),
                  Colors.white.withValues(alpha: 0.18),
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.28),
                ],
          stops: const [0.0, 0.36, 0.72, 1.0],
        ).createShader(rect),
    );

    // Curved upper-edge meniscus reflection simulating lens thickness.
    final sheenHeight = size.height * 0.42;
    final sheenRect = Rect.fromLTWH(0, 0, size.width, sheenHeight);
    canvas.save();
    canvas.clipRRect(rrect);
    final sheenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, sheenHeight * 0.48)
      ..quadraticBezierTo(
        size.width * 0.5,
        sheenHeight * 0.96,
        0,
        sheenHeight * 0.58,
      )
      ..close();
    canvas.drawPath(
      sheenPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.12 : 0.34),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(sheenRect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlassBodyPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.isDark != isDark;
  }
}

class _LiquidGlassRimPainter extends CustomPainter {
  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.strokeWidth,
    required this.topColor,
    required this.midColor,
    required this.bottomColor,
    required this.isDark,
    required this.chromaticEdge,
    required this.glareCenter,
    required this.glareIntensity,
  });

  final BorderRadius borderRadius;
  final double strokeWidth;
  final Color topColor;
  final Color midColor;
  final Color bottomColor;
  final bool isDark;
  final bool chromaticEdge;
  final Offset? glareCenter;
  final double glareIntensity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outerRRect = borderRadius.toRRect(rect).deflate(strokeWidth / 2);

    // Optional soft pointer glare clipped inside the glass panel.
    if (glareCenter != null && glareIntensity > 0.01) {
      final radius = (size.longestSide * 0.55).clamp(90.0, 240.0);
      final glareRect = Rect.fromCircle(center: glareCenter!, radius: radius);
      canvas.save();
      canvas.clipRRect(borderRadius.toRRect(rect));
      canvas.drawCircle(
        glareCenter!,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(
                alpha: (isDark ? 0.20 : 0.38) * glareIntensity,
              ),
              Colors.white.withValues(
                alpha: (isDark ? 0.05 : 0.10) * glareIntensity,
              ),
              Colors.transparent,
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(glareRect),
      );
      canvas.restore();
    }

    // Optional prismatic cyan / champagne / violet micro-refraction along edge.
    if (chromaticEdge) {
      final chromaticAlpha = isDark ? 0.28 : 0.24;
      canvas.drawRRect(
        outerRRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth + 0.6
          ..shader = SweepGradient(
            colors: [
              const Color(0xFF67E8F9).withValues(alpha: chromaticAlpha),
              Colors.transparent,
              const Color(0xFFE8C97A).withValues(alpha: chromaticAlpha),
              Colors.transparent,
              const Color(0xFFC4B5FD).withValues(alpha: chromaticAlpha),
              Colors.transparent,
              const Color(0xFF67E8F9).withValues(alpha: chromaticAlpha),
            ],
            stops: const [0.0, 0.16, 0.36, 0.54, 0.72, 0.88, 1.0],
          ).createShader(rect),
      );
    }

    // Outer primary specular bevel.
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, midColor, bottomColor],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(rect),
    );

    // Inner hairline bevel giving a subtle thick-edge reflection.
    final innerInset = strokeWidth + 0.9;
    final innerRRect = borderRadius.toRRect(rect).deflate(innerInset);
    if (innerRRect.width > 0 && innerRRect.height > 0) {
      canvas.drawRRect(
        innerRRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: isDark ? 0.16 : 0.42),
              Colors.transparent,
              Colors.white.withValues(alpha: isDark ? 0.06 : 0.18),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topColor != topColor ||
        oldDelegate.midColor != midColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.chromaticEdge != chromaticEdge ||
        oldDelegate.glareCenter != glareCenter ||
        oldDelegate.glareIntensity != glareIntensity;
  }
}
