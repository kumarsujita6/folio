import 'package:material_ui/material_ui.dart';

import 'card_skin.dart';
import 'procedural_card_painter.dart';

/// Standard ISO-7810 ID-1 credit-card aspect ratio (85.60 x 53.98 mm ~ 1.586).
const double kCardAspectRatio = 1.586;

/// Hardware-realistic procedural card widget -- zero bundled bank logos or PNGs.
class ProceduralCardWidget extends StatelessWidget {
  const ProceduralCardWidget({
    super.key,
    required this.skinId,
    required this.headerTitle,
    required this.subtitle,
    required this.last4,
    this.network = 'Visa',
    this.badgeText,
    this.badgeColor,
    this.footerRight,
    this.showChip = true,
    this.tiltX = 0.0,
    this.tiltY = 0.0,
    this.cornerRadius = 20.0,
    this.compact = false,
  });

  final String skinId;
  final String headerTitle;
  final String subtitle;
  final String last4;
  final String network;
  final String? badgeText;
  final Color? badgeColor;
  final Widget? footerRight;
  final bool showChip;
  final double tiltX;
  final double tiltY;
  final double cornerRadius;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final skin = CardSkins.byId(skinId);
    return AspectRatio(
      aspectRatio: kCardAspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cornerRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: compact ? 0.35 : 0.55),
              blurRadius: compact ? 10 : 28,
              offset: Offset(tiltX * -6, compact ? 4 : 14),
              spreadRadius: compact ? -2 : -4,
            ),
            if (!compact)
              BoxShadow(
                color: skin.accentColor.withValues(alpha: 0.14),
                blurRadius: 36,
                offset: const Offset(0, 12),
                spreadRadius: -10,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cornerRadius),
          child: CustomPaint(
            painter: ProceduralCardPainter(
              skin: skin,
              tiltX: tiltX,
              tiltY: tiltY,
              cornerRadius: cornerRadius,
              isCompact: compact,
            ),
            child: Padding(
              padding: compact
                  ? const EdgeInsets.symmetric(horizontal: 7, vertical: 6)
                  : const EdgeInsets.all(18),
              child: compact ? _buildCompact(skin) : _buildFull(skin),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompact(CardSkin skin) {
    final maskedPreview =
        last4.replaceAll('\u2022', '').isEmpty ? last4 : '\u2022\u2022 $last4';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          headerTitle.toUpperCase(),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: skin.textColor,
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    maskedPreview,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: skin.textColor.withValues(alpha: 0.92),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 8,
              height: 5.5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1.5),
                gradient: LinearGradient(colors: skin.chipColors),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFull(CardSkin skin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top row: Uppercase geometric bank header + optional status chip
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headerTitle.toUpperCase(),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: skin.textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: skin.subtleTextColor.withValues(alpha: 0.9),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
            if (badgeText != null) ...[
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        (badgeColor ?? skin.accentColor).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: (badgeColor ?? skin.accentColor)
                          .withValues(alpha: 0.5),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    badgeText!,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: skin.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),

        const Spacer(),

        // Middle hardware row: EMV chip + contactless waves
        if (showChip)
          Row(
            children: [
              CustomPaint(
                size: const Size(38, 28),
                painter: EmvChipPainter(colors: skin.chipColors),
              ),
              const SizedBox(width: 10),
              CustomPaint(
                size: const Size(18, 18),
                painter: ContactlessIconPainter(
                  color: skin.subtleTextColor.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),

        const Spacer(),

        // Bottom row: Masked last-4 digits + minimalist network badge
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '\u2022\u2022\u2022\u2022  $last4',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: skin.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            footerRight ?? _MinimalNetworkBadge(network: network, skin: skin),
          ],
        ),
      ],
    );
  }
}

/// Minimalist geometric network badge -- no third-party raster logos.
class _MinimalNetworkBadge extends StatelessWidget {
  const _MinimalNetworkBadge({required this.network, required this.skin});

  final String network;
  final CardSkin skin;

  @override
  Widget build(BuildContext context) {
    final norm = network.toLowerCase();
    if (norm == 'mastercard') {
      return SizedBox(
        width: 38,
        height: 24,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 2,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEB001B).withValues(alpha: 0.85),
                ),
              ),
            ),
            Positioned(
              right: 2,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF79E1B).withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (norm == 'amex') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: skin.textColor.withValues(alpha: 0.65),
            width: 1.2,
          ),
        ),
        child: Text(
          'AMEX',
          style: TextStyle(
            color: skin.textColor,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
      );
    }

    if (norm == 'rupay') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'RuPay',
            style: TextStyle(
              color: skin.textColor,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(width: 2),
          Icon(
            Icons.double_arrow_rounded,
            size: 15,
            color: skin.accentColor,
          ),
        ],
      );
    }

    if (norm == 'visa') {
      return Text(
        'VISA',
        style: TextStyle(
          color: skin.textColor,
          fontSize: 17,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: 1.8,
        ),
      );
    }

    return Text(
      network.toUpperCase(),
      style: TextStyle(
        color: skin.textColor.withValues(alpha: 0.9),
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
      ),
    );
  }
}
