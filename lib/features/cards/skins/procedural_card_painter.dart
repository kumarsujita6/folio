import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'card_skin.dart';

/// Renders one of Folio's 10 luxury procedural skins with hardware realism:
/// bespoke vector pattern, 2â€“3% surface grain, 1px translucent inner rim, and
/// dynamic diagonal metallic sheen responding to gyroscope tilt.
class ProceduralCardPainter extends CustomPainter {
  const ProceduralCardPainter({
    required this.skin,
    this.tiltX = 0.0,
    this.tiltY = 0.0,
    this.cornerRadius = 20.0,
    this.isCompact = false,
  });

  final CardSkin skin;
  final double tiltX; // -1.0 .. 1.0
  final double tiltY; // -1.0 .. 1.0
  final double cornerRadius;
  final bool isCompact;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius));

    canvas.save();
    canvas.clipRRect(rrect);

    // 1. Base rich gradient
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-0.9 + tiltX * 0.25, -1.0 + tiltY * 0.25),
        end: Alignment(0.9 - tiltX * 0.15, 1.0 - tiltY * 0.15),
        colors: skin.gradientColors,
        stops: const [0.0, 0.52, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    // 2. Skin-specific procedural vector art
    switch (skin.id) {
      case 'midnight_cyber':
        _paintMidnightCyber(canvas, size);
      case 'royal_sapphire':
        _paintRoyalSapphire(canvas, size);
      case 'crimson_silk':
        _paintCrimsonSilk(canvas, size);
      case 'brushed_obsidian':
        _paintBrushedObsidian(canvas, size);
      case 'oceanic_slate':
        _paintOceanicSlate(canvas, size);
      case 'terracotta_glow':
        _paintTerracottaGlow(canvas, size);
      case 'emerald_carbon':
        _paintEmeraldCarbon(canvas, size);
      case 'matte_gold':
        _paintMatteGold(canvas, size);
      case 'arctic_silver':
        _paintArcticSilver(canvas, size);
      case 'velvet_violet':
        _paintVelvetViolet(canvas, size);
      default:
        _paintMidnightCyber(canvas, size);
    }

    // 3. Subtle 2â€“3% surface grain (deterministic, zero bitmap assets)
    if (!isCompact) {
      _paintSurfaceGrain(canvas, size);
    }

    // 4. Dynamic diagonal metallic sheen responding to gyroscope tilt
    final sheenOffset = (tiltX * 0.45) + (tiltY * 0.22);
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-1.1 + sheenOffset, -1.0),
        end: Alignment(1.1 + sheenOffset, 1.0),
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: isCompact ? 0.06 : 0.04),
          Colors.white.withValues(alpha: isCompact ? 0.10 : 0.14),
          Colors.white.withValues(alpha: 0.03),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.34, 0.48, 0.62, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, sheenPaint);

    // 5. Crisp 1px translucent inner edge rim
    final rimRect = rect.deflate(0.75);
    final rimRRect = RRect.fromRectAndRadius(
      rimRect,
      Radius.circular((cornerRadius - 0.75).clamp(2.0, cornerRadius)),
    );
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          skin.rimColor.withValues(alpha: (skin.rimColor.a * 1.4).clamp(0, 1)),
          Colors.white.withValues(alpha: 0.08),
          skin.rimColor.withValues(alpha: (skin.rimColor.a * 0.5).clamp(0, 1)),
        ],
      ).createShader(rect);
    canvas.drawRRect(rimRRect, rimPaint);

    canvas.restore();
  }

  void _paintMidnightCyber(Canvas canvas, Size size) {
    // Subtle corner nebula glow
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.78, -0.7),
        radius: 0.9,
        colors: [
          const Color(0xFF536DFE).withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    final linePaint = Paint()
      ..color = const Color(0xFF91A4FF).withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompact ? 0.6 : 1.0;
    final nodePaint = Paint()
      ..color = const Color(0xFFB5C2FF).withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final paths = <List<Offset>>[
      [Offset(w * 0.52, 0), Offset(w * 0.52, h * 0.24), Offset(w * 0.66, h * 0.42), Offset(w, h * 0.42)],
      [Offset(w * 0.62, 0), Offset(w * 0.62, h * 0.16), Offset(w * 0.74, h * 0.30), Offset(w * 0.92, h * 0.30)],
      [Offset(w * 0.44, h), Offset(w * 0.58, h * 0.76), Offset(w * 0.80, h * 0.76), Offset(w * 0.88, h * 0.62)],
      [Offset(0, h * 0.72), Offset(w * 0.20, h * 0.72), Offset(w * 0.30, h * 0.88)],
      [Offset(w * 0.72, h), Offset(w * 0.72, h * 0.56), Offset(w * 0.86, h * 0.56)],
    ];

    for (final pts in paths) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, linePaint);
      canvas.drawCircle(pts.last, isCompact ? 1.5 : 2.6, nodePaint);
    }
  }

  void _paintRoyalSapphire(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.75, -0.7),
        radius: 1.0,
        colors: [
          const Color(0xFF4D94FF).withValues(alpha: 0.32),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompact ? 0.6 : 1.0;

    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 6; i++) {
      final yOffset = h * (0.28 + i * 0.14);
      final path = Path()
        ..moveTo(-w * 0.1, yOffset)
        ..cubicTo(
          w * 0.28,
          yOffset - h * 0.28,
          w * 0.62,
          yOffset + h * 0.24,
          w * 1.1,
          yOffset - h * 0.12,
        );
      canvas.drawPath(path, stroke);
    }
  }

  void _paintCrimsonSilk(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final ribbon1 = Path()
      ..moveTo(-w * 0.1, h * 0.85)
      ..cubicTo(w * 0.25, h * 0.18, w * 0.62, h * 1.05, w * 1.1, h * 0.12)
      ..lineTo(w * 1.1, h * 0.56)
      ..cubicTo(w * 0.65, h * 1.15, w * 0.28, h * 0.42, -w * 0.1, h * 1.08)
      ..close();

    canvas.drawPath(
      ribbon1,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFF6B8A).withValues(alpha: 0.18),
            const Color(0xFF9F1239).withValues(alpha: 0.08),
            const Color(0xFFFFA3B8).withValues(alpha: 0.16),
          ],
        ).createShader(Offset.zero & size),
    );

    final ribbon2 = Path()
      ..moveTo(w * 0.15, -h * 0.1)
      ..cubicTo(w * 0.45, h * 0.45, w * 0.82, h * 0.05, w * 1.12, h * 0.62)
      ..lineTo(w * 1.12, h * 0.88)
      ..cubicTo(w * 0.72, h * 0.28, w * 0.35, h * 0.70, w * 0.0, -h * 0.1)
      ..close();

    canvas.drawPath(
      ribbon2,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFFFFFF).withValues(alpha: 0.07),
            const Color(0xFFF43F5E).withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(Offset.zero & size),
    );
  }

  void _paintBrushedObsidian(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft champagne ambient sheen from top-center
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.85),
          radius: 1.15,
          colors: [
            const Color(0xFFD9B878).withValues(alpha: 0.13),
            Colors.transparent,
          ],
        ).createShader(Offset.zero & size),
    );

    // Dense horizontal brushed-metal hairlines
    final rnd = math.Random(42);
    final linePaint = Paint()..strokeWidth = 0.5;
    final step = isCompact ? 3.5 : 2.2;
    for (double y = 0; y < h; y += step) {
      final alpha = 0.015 + rnd.nextDouble() * 0.032;
      linePaint.color = rnd.nextBool()
          ? Colors.white.withValues(alpha: alpha)
          : Colors.black.withValues(alpha: alpha * 1.4);
      canvas.drawLine(Offset(0, y), Offset(w, y), linePaint);
    }

    // Subtle geometric crest corner accent
    final accent = Paint()
      ..color = const Color(0xFFD9B878).withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompact ? 0.6 : 1.0;
    canvas.drawCircle(Offset(w * 0.88, h * 0.84), h * 0.34, accent);
    canvas.drawCircle(Offset(w * 0.88, h * 0.84), h * 0.48, accent);
  }

  void _paintOceanicSlate(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.75, 0.55),
          radius: 0.95,
          colors: [
            const Color(0xFF14B8A6).withValues(alpha: 0.32),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    // Crisp diagonal light streaks
    final streaks = [
      (start: 0.12, width: 0.12, alpha: 0.07),
      (start: 0.38, width: 0.04, alpha: 0.12),
      (start: 0.56, width: 0.18, alpha: 0.05),
    ];
    for (final s in streaks) {
      final x = size.width * s.start;
      final bw = size.width * s.width;
      final path = Path()
        ..moveTo(x + size.height * 0.45, 0)
        ..lineTo(x + size.height * 0.45 + bw, 0)
        ..lineTo(x + bw - size.height * 0.25, size.height)
        ..lineTo(x - size.height * 0.25, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFFCCFBF1).withValues(alpha: s.alpha),
      );
    }
  }

  void _paintTerracottaGlow(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = Offset(size.width * 0.82, size.height * 0.22);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.65, -0.55),
          radius: 1.05,
          colors: [
            const Color(0xFFFF7A3D).withValues(alpha: 0.42),
            const Color(0xFFB44A1D).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompact ? 0.6 : 1.0;
    final count = isCompact ? 4 : 7;
    for (var i = 1; i <= count; i++) {
      arcPaint.color = const Color(0xFFFFC194).withValues(alpha: 0.14 - i * 0.012);
      canvas.drawCircle(center, i * size.height * (isCompact ? 0.22 : 0.16), arcPaint);
    }
  }

  void _paintEmeraldCarbon(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.6, -0.6),
          radius: 0.95,
          colors: [
            const Color(0xFF10B981).withValues(alpha: 0.24),
            Colors.transparent,
          ],
        ).createShader(Offset.zero & size),
    );

    // Fine hexagonal carbon-fiber micro-weave
    final r = isCompact ? 8.0 : 10.5;
    final dx = r * 1.5;
    final dy = r * math.sqrt(3);
    final hexPaint = Paint()
      ..color = const Color(0xFF6EE7B7).withValues(alpha: 0.065)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    for (double x = -r; x < size.width + r; x += dx) {
      final col = (x / dx).round();
      final yOffset = col.isOdd ? dy / 2 : 0.0;
      for (double y = -r; y < size.height + r; y += dy) {
        final cx = x;
        final cy = y + yOffset;
        final path = Path();
        for (var i = 0; i < 6; i++) {
          final angle = (math.pi / 3) * i;
          final px = cx + r * 0.88 * math.cos(angle);
          final py = cy + r * 0.88 * math.sin(angle);
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, hexPaint);
      }
    }
  }

  void _paintMatteGold(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Soft metallic sheen bands
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1.0, -0.5),
          end: Alignment(1.0, 0.6),
          colors: [
            Color(0x28FFF4D6),
            Color(0x00000000),
            Color(0x36FFE7B0),
            Color(0x18000000),
            Color(0x22FFF4D6),
          ],
          stops: [0.0, 0.25, 0.48, 0.72, 1.0],
        ).createShader(rect),
    );

    // Fine brushed lines
    final rnd = math.Random(99);
    final linePaint = Paint()..strokeWidth = 0.5;
    final step = isCompact ? 3.5 : 2.3;
    for (double y = 0; y < size.height; y += step) {
      final alpha = 0.02 + rnd.nextDouble() * 0.03;
      linePaint.color = rnd.nextBool()
          ? const Color(0xFFFFF8E1).withValues(alpha: alpha)
          : const Color(0xFF3E2707).withValues(alpha: alpha * 1.2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  void _paintArcticSilver(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final facet1 = Path()
      ..moveTo(w * 0.35, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.65)
      ..lineTo(w * 0.62, h)
      ..close();
    canvas.drawPath(
      facet1,
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );

    final facet2 = Path()
      ..moveTo(0, h * 0.48)
      ..lineTo(w * 0.48, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      facet2,
      Paint()..color = const Color(0xFF334155).withValues(alpha: 0.10),
    );

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 0.7;
    canvas.drawLine(Offset(w * 0.35, 0), Offset(w * 0.62, h), linePaint);
  }

  void _paintVelvetViolet(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Soft luminous mesh orbs
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.55, -0.35),
          radius: 0.75,
          colors: [
            const Color(0xFFA855F7).withValues(alpha: 0.46),
            const Color(0xFF7E22CE).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.75, 0.75),
          radius: 0.65,
          colors: [
            const Color(0xFFEC4899).withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    final orbit = Paint()
      ..color = const Color(0xFFE9D5FF).withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompact ? 0.5 : 0.9;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.72, size.height * 0.48),
        width: size.width * 0.68,
        height: size.height * 0.86,
      ),
      orbit,
    );
  }

  void _paintSurfaceGrain(Canvas canvas, Size size) {
    // Lightweight deterministic ~2â€“3% matte grain specks
    final rnd = math.Random(1337);
    final speckLight = Paint()..color = Colors.white.withValues(alpha: 0.028);
    final speckDark = Paint()..color = Colors.black.withValues(alpha: 0.03);
    final count = 240;
    for (var i = 0; i < count; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      canvas.drawRect(
        Rect.fromLTWH(x, y, 1.1, 1.1),
        i.isEven ? speckLight : speckDark,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProceduralCardPainter oldDelegate) {
    return oldDelegate.skin.id != skin.id ||
        oldDelegate.tiltX != tiltX ||
        oldDelegate.tiltY != tiltY ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.isCompact != isCompact;
  }
}

/// Crisp vector metallic EMV chip painter.
class EmvChipPainter extends CustomPainter {
  const EmvChipPainter({required this.colors});

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.height * 0.22));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );

    final line = Paint()
      ..color = Colors.black.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    final w = size.width;
    final h = size.height;
    // Center rounded contact pad
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, h * 0.24, w * 0.40, h * 0.52),
        const Radius.circular(2.5),
      ),
      line,
    );
    // Horizontal splits
    canvas.drawLine(Offset(0, h * 0.36), Offset(w * 0.30, h * 0.36), line);
    canvas.drawLine(Offset(0, h * 0.64), Offset(w * 0.30, h * 0.64), line);
    canvas.drawLine(Offset(w * 0.70, h * 0.36), Offset(w, h * 0.36), line);
    canvas.drawLine(Offset(w * 0.70, h * 0.64), Offset(w, h * 0.64), line);
    // Vertical top/bottom splits
    canvas.drawLine(Offset(w * 0.50, 0), Offset(w * 0.50, h * 0.24), line);
    canvas.drawLine(Offset(w * 0.50, h * 0.76), Offset(w * 0.50, h), line);

    // Inner specular highlight
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant EmvChipPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// Crisp vector NFC contactless wave icon.
class ContactlessIconPainter extends CustomPainter {
  const ContactlessIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width * 0.18, size.height * 0.5);
    for (var i = 0; i < 3; i++) {
      final radius = size.width * (0.28 + i * 0.22);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -0.62,
        1.24,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ContactlessIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
