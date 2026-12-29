import 'package:material_ui/material_ui.dart';

import 'card_skin.dart';
import 'network_badge_widget.dart';
import 'procedural_card_painter.dart';

/// Standard ISO-7810 ID-1 credit-card aspect ratio (85.60 x 53.98 mm ~ 1.586).
const double kCardAspectRatio = 1.586;

/// Hardware-realistic procedural card widget -- zero bundled bank logos or PNGs.
/// All decorative layers are wrapped in [IgnorePointer] so vertical scroll
/// gestures pass cleanly to parent scroll containers.
class ProceduralCardWidget extends StatelessWidget {
  const ProceduralCardWidget({
    super.key,
    required this.skinId,
    required this.headerTitle,
    required this.subtitle,
    required this.last4,
    this.network = 'Other',
    this.badgeText,
    this.badgeColor,
    this.peekHeaderRight,
    this.showTopScrim = false,
    this.footerRight,
    this.showChip = true,
    this.isContactless = true,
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

  /// Optional crisp amount displayed in the top-right peeking strip (e.g. inside
  /// the expanded vertical cascade stack).
  final String? peekHeaderRight;

  /// Adds a subtle top dark gradient scrim inside the card bounds so peeking
  /// header text stays legible on lighter skins.
  final bool showTopScrim;
  final Widget? footerRight;
  final bool showChip;
  final bool isContactless;
  final double tiltX;
  final double tiltY;
  final double cornerRadius;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final skin = CardSkins.byId(skinId);
    return IgnorePointer(
      child: AspectRatio(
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
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  if (showTopScrim && !compact)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 62,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.34),
                              Colors.black.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: compact
                        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
                        : const EdgeInsets.all(20),
                    child: compact ? _buildCompact(skin) : _buildFull(skin),
                  ),
                ],
              ),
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
            NetworkBadgeWidget(
              network: network,
              skin: skin,
              compact: true,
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
            if (badgeText != null || peekHeaderRight != null) ...[
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (peekHeaderRight != null)
                      Flexible(
                        child: Text(
                          peekHeaderRight!,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: showTopScrim
                                ? Colors.white
                                : skin.textColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    if (peekHeaderRight != null && badgeText != null)
                      const SizedBox(width: 6),
                    if (badgeText != null)
                      Flexible(
                        fit: FlexFit.loose,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: (badgeColor ?? skin.accentColor)
                                .withValues(alpha: 0.24),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: (badgeColor ?? skin.accentColor)
                                  .withValues(alpha: 0.55),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            badgeText!,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: showTopScrim
                                  ? Colors.white
                                  : skin.textColor,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),

        const Spacer(),

        // Middle hardware row: crisp beveled EMV chip + optional contactless waves
        if (showChip)
          Row(
            children: [
              CustomPaint(
                size: const Size(38, 28),
                painter: EmvChipPainter(colors: skin.chipColors),
              ),
              if (isContactless) ...[
                const SizedBox(width: 10),
                CustomPaint(
                  size: const Size(18, 18),
                  painter: ContactlessIconPainter(
                    color: skin.subtleTextColor.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),

        const Spacer(),

        // Bottom row: Masked last-4 digits + minimalist vector network emblem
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
            footerRight ?? NetworkBadgeWidget(network: network, skin: skin),
          ],
        ),
      ],
    );
  }
}
