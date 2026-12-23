import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_tokens.dart';
import '../../../core/utils/currency_formatter.dart';

/// Smooth rolling odometer animation for currency amounts with tabular digits.
class OdometerAmount extends StatelessWidget {
  const OdometerAmount({
    super.key,
    required this.amount,
    required this.style,
    this.duration = const Duration(milliseconds: 650),
  });

  final double amount;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final disabled = MediaQuery.disableAnimationsOf(context);
    final resolvedSize = style.fontSize ?? 34;
    final tightStyle = resolvedSize >= 28 && style.letterSpacing == null
        ? style.copyWith(
            letterSpacing: FolioTypography.trackingPx(
              resolvedSize,
              FolioTypography.displayTrackingEm,
            ),
          )
        : style;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount),
      duration: disabled ? Duration.zero : duration,
      curve: Curves.easeOutExpo,
      builder: (context, value, _) {
        return Text(
          CurrencyFormatter.formatInr(value),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: tightStyle.tabular,
        );
      },
    );
  }
}
