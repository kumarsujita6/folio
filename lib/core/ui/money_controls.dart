import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/money.dart';

Future<T?> showMoneySheet<T>(
  BuildContext context,
  String title,
  List<Widget> Function(BuildContext) content,
) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (ctx) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(ctx).textTheme.titleLarge!.tabular),
          const SizedBox(height: FolioSpacing.md),
          ...content(ctx),
        ],
      ),
    ),
  ),
);

class AmountDisplay extends StatelessWidget {
  const AmountDisplay(this.value, {super.key});
  final double value;
  @override
  Widget build(BuildContext context) {
    final parts = CurrencyFormatter.formatInr(
      value,
      forceDecimals: true,
    ).split('.');
    final type = Theme.of(context).textTheme;
    return Center(
      child: Semantics(
        label: parts.join('.'),
        excludeSemantics: true,
        child: SplitDecimalAmount(
          value: value,
          wholeFormattedText: parts.first,
          decimalText: '.${parts.last}',
          wholeStyle: type.displaySmall!.tabular,
          decimalStyle: type.headlineSmall!.tabular.copyWith(
            color: context.folioTextSecondary,
          ),
        ),
      ),
    );
  }
}

class MoneyControls extends StatefulWidget {
  const MoneyControls({
    super.key,
    required this.controller,
    required this.limit,
    required this.onChanged,
    this.alreadyPaid = 0,
  });
  final TextEditingController controller;
  final double limit, alreadyPaid;
  final VoidCallback onChanged;

  @override
  State<MoneyControls> createState() => _MoneyControlsState();
}

class _MoneyControlsState extends State<MoneyControls> {
  bool keypad = false;
  TextEditingController get controller => widget.controller;
  double get limit => widget.limit;
  void update(String next) {
    if (!RegExp(r'^\d{0,10}(?:\.\d{0,2})?$').hasMatch(next)) return;
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    String input() => controller.text;
    final parsed = double.tryParse(input()) ?? 0;
    final value = parsed.isFinite ? parsed : 0.0;
    final exact = limit <= 0 || keypad;
    final step = limit < 1
        ? .01
        : limit < 100
        ? 1.0
        : (limit / 100).ceilToDouble();
    return Column(
      children: [
        if (limit > 0) ...[
          RadialTickGauge(
            size: 82,
            tickCount: 36,
            tickLength: 8,
            activeColor: context.folioAccent,
            progress:
                (widget.alreadyPaid + value) / (widget.alreadyPaid + limit),
          ),
          TextButton.icon(
            onPressed: () => setState(() => keypad = !keypad),
            icon: Icon(
              keypad ? LucideIcons.ruler : LucideIcons.calculator,
              size: 18,
            ),
            label: Text(keypad ? 'Use ruler' : 'Use keypad'),
          ),
        ],
        if (!exact)
          HorizontalRulerSlider(
            min: 0,
            max: limit,
            value: value.clamp(0, limit),
            step: step,
            majorStep: step * 10,
            height: 60,
            labelColor: context.folioTextSecondary,
            labelFormatter: CurrencyFormatter.formatCompact,
            accentColor: context.folioAccent,
            onChanged: (v) => update(Money.edit(v)),
          )
        else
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
          accentColor: context.folioAccent,
          onDone: () => Navigator.pop(context),
        ),
      ),
    ),
  );
}
