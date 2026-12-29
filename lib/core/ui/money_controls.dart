import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/money.dart';

class MoneyControls extends StatelessWidget {
  const MoneyControls({
    super.key,
    required this.controller,
    required this.limit,
    required this.onChanged,
  });
  final TextEditingController controller;
  final double limit;
  final VoidCallback onChanged;

  void update(String next) {
    if (!RegExp(r'^\d{0,10}(?:\.\d{0,2})?$').hasMatch(next)) return;
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    String input() => controller.text;
    final value = double.tryParse(input()) ?? 0;
    final step = limit < 1
        ? .01
        : limit < 100
        ? 1.0
        : (limit / 100).ceilToDouble();
    return Column(
      children: [
        if (limit > 0)
          HorizontalRulerSlider(
            min: 0,
            max: limit,
            value: value.isFinite ? value.clamp(0, limit) : 0,
            step: step,
            majorStep: step * 10,
            height: 60,
            labelFormatter: CurrencyFormatter.formatCompact,
            accentColor: context.folioAccent,
            onChanged: (v) => update(Money.edit(v)),
          ),
        TactileNumericKeypad(
          showOperators: false,
          keyHeight: 48,
          spacing: FolioSpacing.xs,
          onDigit: (digit) =>
              update(input() == '0' ? digit : '${input()}$digit'),
          onDecimal: () => update(input().isEmpty ? '0.' : '${input()}.'),
          onBackspace: () {
            final text = input();
            if (text.isNotEmpty) update(text.substring(0, text.length - 1));
          },
        ),
      ],
    );
  }
}

class MoneyReceipt extends StatelessWidget {
  const MoneyReceipt({
    super.key,
    required this.title,
    required this.amount,
    required this.subtitle,
    required this.progress,
    required this.progressLabel,
    required this.rows,
  });
  final String title, subtitle, progressLabel;
  final double amount, progress;
  final List<ReceiptSummaryRow> rows;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(FolioSpacing.md),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: FolioTypography.fontFamily).tabular,
        child: TransactionSuccessStage(
          title: title,
          amountText: CurrencyFormatter.formatInr(amount, forceDecimals: true),
          subtitle: subtitle,
          progress: progress.clamp(0, 1),
          progressLabel: progressLabel,
          summaryRows: rows,
          accentColor: FolioColors.roseLight,
          onDone: () => Navigator.pop(context),
        ),
      ),
    ),
  );
}
