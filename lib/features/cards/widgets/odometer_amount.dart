import 'package:material_ui/material_ui.dart';

import '../../../core/utils/currency_formatter.dart';

/// Smooth rolling odometer animation for currency amounts (e.g., INR 48,250).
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
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount),
      duration: disabled ? Duration.zero : duration,
      curve: Curves.easeOutExpo,
      builder: (context, value, _) {
        return Text(
          CurrencyFormatter.formatInr(value),
          style: style.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
      },
    );
  }
}
