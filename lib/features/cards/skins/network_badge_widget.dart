import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'card_network.dart';
import 'card_skin.dart';

/// DPI-independent CustomPainter geometric card network emblems.
/// Zero external PNGs or trademarked raster files.
class NetworkBadgeWidget extends StatelessWidget {
  const NetworkBadgeWidget({
    super.key,
    required this.network,
    required this.skin,
    this.compact = false,
  });

  final String network;
  final CardSkin skin;
  final bool compact;

  bool get _isLightSkin => skin.textColor.computeLuminance() < 0.35;

  @override
  Widget build(BuildContext context) {
    final parsed = CardNetwork.parse(network);
    final ink = _isLightSkin
        ? const Color(0xFF141824)
        : skin.textColor;

    final Widget mark = switch (parsed) {
      CardNetwork.visa => _buildVisa(ink),
      CardNetwork.mastercard => _buildMastercard(),
      CardNetwork.rupay => _buildRuPay(ink),
      CardNetwork.dinersClub => _buildDinersClub(ink),
      CardNetwork.amex => _buildAmex(ink),
      CardNetwork.other => _buildOther(ink),
    };

    return IgnorePointer(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: mark,
      ),
    );
  }

  Widget _buildVisa(Color ink) {
    if (compact) {
      return CustomPaint(
        size: const Size(16, 8),
        painter: _VisaRibbonPainter(
          primary: ink,
          accent: _isLightSkin ? const Color(0xFF1D4ED8) : skin.accentColor,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(14, 11),
          painter: _VisaRibbonPainter(
            primary: ink.withValues(alpha: 0.9),
            accent: _isLightSkin ? const Color(0xFF1D4ED8) : skin.accentColor,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'VISA',
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: ink,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildMastercard() {
    final w = compact ? 15.0 : 34.0;
    final h = compact ? 10.0 : 21.0;
    return CustomPaint(
      size: Size(w, h),
      painter: const _MastercardCirclesPainter(),
    );
  }

  Widget _buildRuPay(Color ink) {
    if (compact) {
      return CustomPaint(
        size: const Size(11, 9),
        painter: const _RuPayChevronPainter(),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'RuPay',
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(width: 3),
        const CustomPaint(
          size: Size(12, 11),
          painter: _RuPayChevronPainter(),
        ),
      ],
    );
  }

  Widget _buildDinersClub(Color ink) {
    if (compact) {
      return CustomPaint(
        size: const Size(12, 12),
        painter: _DinersDiscPainter(color: ink),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(20, 20),
          painter: _DinersDiscPainter(color: ink),
        ),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'DINERS',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: ink,
                fontSize: 8.5,
                height: 1.0,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
            Text(
              'CLUB',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: ink.withValues(alpha: 0.8),
                fontSize: 8.0,
                height: 1.08,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmex(Color ink) {
    final badgeBg = _isLightSkin
        ? const Color(0xFF1D4ED8).withValues(alpha: 0.14)
        : const Color(0xFF60A5FA).withValues(alpha: 0.2);
    final borderColor = _isLightSkin
        ? const Color(0xFF1E3A8A).withValues(alpha: 0.6)
        : ink.withValues(alpha: 0.72);
    if (compact) {
      return Container(
        width: 11,
        height: 8,
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: borderColor, width: 0.9),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Text(
        'AMEX',
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          color: ink,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _buildOther(Color ink) {
    if (compact) {
      return CustomPaint(
        size: const Size(11, 8),
        painter: _GenericCardGlyphPainter(color: ink),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(15, 11),
          painter: _GenericCardGlyphPainter(color: ink),
        ),
        const SizedBox(width: 4),
        Text(
          'CARD',
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: ink.withValues(alpha: 0.85),
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _VisaRibbonPainter extends CustomPainter {
  const _VisaRibbonPainter({required this.primary, required this.accent});

  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final topBar = Path()
      ..moveTo(w * 0.18, h * 0.18)
      ..lineTo(w, h * 0.18)
      ..lineTo(w * 0.82, h * 0.50)
      ..lineTo(0, h * 0.50)
      ..close();
    final lowBar = Path()
      ..moveTo(w * 0.30, h * 0.62)
      ..lineTo(w * 0.96, h * 0.62)
      ..lineTo(w * 0.84, h * 0.88)
      ..lineTo(w * 0.18, h * 0.88)
      ..close();
    canvas.drawPath(topBar, Paint()..color = primary);
    canvas.drawPath(lowBar, Paint()..color = accent.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(covariant _VisaRibbonPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.accent != accent;
}

class _MastercardCirclesPainter extends CustomPainter {
  const _MastercardCirclesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.48;
    final cy = size.height / 2;
    final leftCx = size.width / 2 - r * 0.56;
    final rightCx = size.width / 2 + r * 0.56;

    canvas.drawCircle(
      Offset(leftCx, cy),
      r,
      Paint()..color = const Color(0xFFEA4335).withValues(alpha: 0.86),
    );
    canvas.drawCircle(
      Offset(rightCx, cy),
      r,
      Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.82),
    );
    canvas.drawCircle(
      Offset(leftCx, cy),
      r,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RuPayChevronPainter extends CustomPainter {
  const _RuPayChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final saffron = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.66, h * 0.5)
      ..lineTo(0, h)
      ..lineTo(w * 0.24, h * 0.5)
      ..close();
    final emerald = Path()
      ..moveTo(w * 0.34, 0)
      ..lineTo(w, h * 0.5)
      ..lineTo(w * 0.34, h)
      ..lineTo(w * 0.58, h * 0.5)
      ..close();

    canvas.drawPath(
      saffron,
      Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.92),
    );
    canvas.drawPath(
      emerald,
      Paint()..color = const Color(0xFF10B981).withValues(alpha: 0.92),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DinersDiscPainter extends CustomPainter {
  const _DinersDiscPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.45;
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, size.shortestSide * 0.085);

    // Outer refined circle
    canvas.drawCircle(center, r, stroke);

    // Split interior arcs evoking the classic minimalist geometric globe/disc
    final innerR = r * 0.56;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      math.pi * 0.62,
      math.pi * 0.76,
      false,
      stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      -math.pi * 0.38,
      math.pi * 0.76,
      false,
      stroke,
    );
    // Crisp central vertical meridian gap line
    canvas.drawLine(
      Offset(center.dx - innerR * 0.16, center.dy - innerR * 0.85),
      Offset(center.dx - innerR * 0.16, center.dy + innerR * 0.85),
      stroke..strokeWidth = math.max(0.8, size.shortestSide * 0.06),
    );
    canvas.drawLine(
      Offset(center.dx + innerR * 0.16, center.dy - innerR * 0.85),
      Offset(center.dx + innerR * 0.16, center.dy + innerR * 0.85),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _DinersDiscPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _GenericCardGlyphPainter extends CustomPainter {
  const _GenericCardGlyphPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height * 0.2),
    );
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(rrect.deflate(0.5), stroke);
    canvas.drawLine(
      Offset(0, size.height * 0.38),
      Offset(size.width, size.height * 0.38),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _GenericCardGlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}
