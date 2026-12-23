import 'package:material_ui/material_ui.dart';

import '../motion/folio_motion.dart';
import '../theme/folio_theme.dart';

/// Subtle card-synced radial atmospheric aura painted behind the Home header
/// and hero card, crossfading smoothly to the focused card's accent hue.
class FolioAmbientBackdrop extends StatelessWidget {
  const FolioAmbientBackdrop({
    super.key,
    required this.accentColor,
    this.height = 460.0,
  });

  final Color accentColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final peakAlpha = isDark ? 0.14 : 0.06;
    final dur = FolioMotion.durationOf(context, FolioMotion.ambientCrossfade);

    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: accentColor),
            duration: dur,
            curve: FolioMotion.curveOf(context, FolioMotion.easeOut),
            builder: (context, animatedColor, _) {
              final hue = animatedColor ?? accentColor;
              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.35),
                    radius: 0.92,
                    colors: [
                      hue.withValues(alpha: peakAlpha),
                      hue.withValues(alpha: peakAlpha * 0.35),
                      hue.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.52, 1.0],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
