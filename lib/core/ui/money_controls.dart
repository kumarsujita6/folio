import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/folio_tactile_ui.dart';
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
    return TactileRollingAmount(
      value: value,
      wholeText: parts.first,
      decimalText: '.${parts.last}',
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
    this.goalTarget,
    this.withdraw = false,
    this.toggle,
  });
  final TextEditingController controller;
  final double limit, alreadyPaid;
  final VoidCallback onChanged;
  final double? goalTarget;
  final bool withdraw;
  final Widget? toggle;

  @override
  State<MoneyControls> createState() => _MoneyControlsState();
}

class _MoneyControlsState extends State<MoneyControls> {
  bool keypad = false, scrubbing = false;
  int? first;
  String? operator;
  String operand = '';
  String? error;

  // The parent always sees the live result in rupees. Incomplete and invalid
  // operations clear the amount, disabling every handoff and recording action.
  String get input => operator == null ? widget.controller.text : operand;

  void update(String next) {
    if (!RegExp(r'^\d{0,10}(?:\.\d{0,2})?$').hasMatch(next)) return;
    error = null;
    if (operator != null) {
      operand = next;
      next = calculate();
    }
    widget.controller.text = next;
    widget.onChanged();
  }

  String calculate() {
    if (operand.isEmpty || operand.endsWith('.')) return '';
    final a = BigInt.from(first!);
    final b = BigInt.from(Money.paise(double.parse(operand)));
    final hundred = BigInt.from(100);
    if (operator == '\u00F7' && b == BigInt.zero) {
      error = 'Cannot divide by zero';
      return '';
    }
    BigInt rounded(BigInt n, BigInt d) => (n + (d >> 1)) ~/ d;
    final result = switch (operator) {
      '+' => a + b,
      '-' => a - b,
      '\u00D7' => rounded(a * b, hundred),
      _ => rounded(a * hundred, b),
    };
    if (result.isNegative || result >= BigInt.from(1000000000000)) {
      error = 'Result outside amount range';
      return '';
    }
    return Money.edit(result.toInt() / 100);
  }

  void selectOperator(String op) {
    final text = widget.controller.text;
    if (operator != null && operand.isEmpty) {
      setState(() => operator = op);
    } else if (text.isNotEmpty && !text.endsWith('.')) {
      first = Money.paise(double.parse(text));
      operator = op;
      update('');
    }
  }

  void clearOperation() {
    operator = null;
    operand = '';
    error = null;
    first = null;
  }

  void backspace() {
    if (input.isNotEmpty) {
      update(input.substring(0, input.length - 1));
    } else if (first != null) {
      final original = Money.edit(first! / 100);
      clearOperation();
      update(original);
    }
  }

  @override
  Widget build(BuildContext context) {
    final limit = widget.limit;
    final value = double.tryParse(widget.controller.text) ?? 0;
    final exact = limit <= 0 || keypad;
    final step = limit < 1 ? .01 : (limit / 100).ceilToDouble();
    final goal = widget.goalTarget;
    final after = widget.alreadyPaid + (widget.withdraw ? -value : value);
    final type = Theme.of(context).textTheme;
    return Column(
      children: [
        if (limit > 0 || goal != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(FolioSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal == null
                              ? 'Bill left after payment'
                              : 'Balance after transfer',
                          style: type.bodySmall,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            CurrencyFormatter.formatInr(
                              goal == null
                                  ? Money.remaining(limit, value)
                                  : after,
                            ),
                            style: type.titleLarge!.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: FolioSpacing.xs),
                  TactileRadialTickGauge(
                    size: 96,
                    tickCount: 36,
                    showCoinTip: scrubbing,
                    progress: after / (goal ?? (widget.alreadyPaid + limit)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: FolioSpacing.sm),
          ?widget.toggle,
          const SizedBox(height: FolioSpacing.sm),
          AmountDisplay(value),
          if (limit > 0)
            TextButton.icon(
              onPressed: () => setState(() {
                clearOperation();
                scrubbing = false;
                keypad = !keypad;
              }),
              icon: Icon(
                keypad ? LucideIcons.ruler : LucideIcons.calculator,
                size: 18,
              ),
              label: Text(keypad ? 'Use ruler' : 'Use keypad'),
            ),
        ],
        if (operator != null)
          Text(
            '${Money.edit(first! / 100)} $operator $operand',
            style: type.titleMedium!.tabular,
          ),
        if (error != null)
          Text(error!, style: TextStyle(color: context.folioError)),
        if (!exact)
          TactileRulerSlider(
            min: 0,
            max: limit,
            value: value.clamp(0, limit),
            step: step,
            majorStep: step * 10,
            labelFormatter: CurrencyFormatter.formatCompact,
            onScrubbingChanged: (v) => setState(() => scrubbing = v),
            onChanged: (v) => update(Money.edit(v)),
          )
        else if (goal == null || limit > 0)
          TactileCalculatorPad(
            onOperator: selectOperator,
            onDigit: (digit) => update(input == '0' ? digit : '$input$digit'),
            onDecimal: () => update(input.isEmpty ? '0.' : '$input.'),
            onBackspace: backspace,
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
    this.style = ConfirmationStyle.walletWave,
  });
  final String title, subtitle, progressLabel;
  final double amount, progress;
  final List<ConfirmationMetric> rows;
  final ConfirmationStyle style;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(FolioSpacing.md),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: FolioTypography.fontFamily).tabular,
        child: TactileConfirmationView(
          style: style,
          eyebrow: title,
          amountText: CurrencyFormatter.formatInr(amount, forceDecimals: true),
          subtitle: subtitle,
          progress: progress.clamp(0, 1),
          progressLabel: progressLabel,
          metrics: rows,
          onDone: () => Navigator.pop(context),
        ),
      ),
    ),
  );
}
