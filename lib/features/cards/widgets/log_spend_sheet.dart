import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../statements/parser/statement_models.dart';

/// Fast bottom sheet for logging an unbilled credit card spend or refund
/// (`Amount` + `Merchant` + `Category` chip) into `card_transactions`.
class LogSpendSheet extends ConsumerStatefulWidget {
  const LogSpendSheet({super.key, required this.card});

  final CreditCardEntry card;

  static Future<void> show(
    BuildContext context, {
    required CreditCardEntry card,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LogSpendSheet(card: card),
    );
  }

  @override
  ConsumerState<LogSpendSheet> createState() => _LogSpendSheetState();
}

class _LogSpendSheetState extends ConsumerState<LogSpendSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _merchantCtrl = TextEditingController();
  String _category = StatementCategories.foodDining;
  bool _isCredit = false;
  DateTime _txDate = DateTime.now();
  bool _saving = false;

  static const _quickCategories = [
    StatementCategories.foodDining,
    StatementCategories.shopping,
    StatementCategories.travelFuel,
    StatementCategories.billsUtilities,
    StatementCategories.insurance,
    StatementCategories.subscriptions,
    StatementCategories.health,
    StatementCategories.other,
  ];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _merchantCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _txDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _txDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final amount = FolioValidators.parseAmount(_amountCtrl.text);
      final merchant = _merchantCtrl.text.trim();
      await ref.read(folioRepositoryProvider).logCardTransaction(
            cardId: widget.card.id,
            txDate: DateTime(_txDate.year, _txDate.month, _txDate.day),
            merchant: merchant,
            amount: amount,
            isCredit: _isCredit,
            category: _category,
            source: 'manual',
          );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.folioBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Log Unbilled ${_isCredit ? 'Refund' : 'Spend'}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${widget.card.bankName} ${widget.card.cardName} (\u2022\u2022 ${widget.card.last4})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Spend'),
                      selected: !_isCredit,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _isCredit = false);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Refund / Credit'),
                      selected: _isCredit,
                      selectedColor: FolioColors.emerald.withValues(alpha: 0.2),
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _isCredit = true);
                      },
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 15),
                      label: Text(DueDateUtils.formatShort(_txDate)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _amountCtrl,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (\u20B9)',
                    prefixText: '\u20B9 ',
                  ),
                  validator: (v) => FolioValidators.amount(
                    v,
                    label: 'amount',
                    allowZero: false,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _merchantCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Merchant',
                    hintText: 'e.g., Swiggy, Amazon, Shell Fuel',
                  ),
                  validator: (v) =>
                      FolioValidators.requiredText(v, label: 'merchant'),
                ),
                const SizedBox(height: 14),
                Text(
                  'CATEGORY',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.1,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final cat in _quickCategories)
                      ChoiceChip(
                        label: Text(cat),
                        selected: _category == cat,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _category = cat);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                    label: Text(
                      _saving
                          ? 'Saving\u2026'
                          : 'Save to Unbilled Cycle',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
