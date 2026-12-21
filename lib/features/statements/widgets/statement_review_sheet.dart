import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../parser/statement_models.dart';
import '../parser/statement_text_utils.dart';

/// Crisp review bottom sheet shown after offline PDF parsing.
/// Lets the user verify/edit matched card, Total Due, Min Due, Due Date, and
/// inspect fee/anomaly warnings before saving and updating the card.
class StatementReviewSheet extends ConsumerStatefulWidget {
  const StatementReviewSheet({
    super.key,
    required this.fileName,
    required this.result,
    required this.cards,
    this.initialCardId,
    this.passwordToSave,
  });

  final String fileName;
  final ParsedStatementResult result;
  final List<CreditCardEntry> cards;
  final int? initialCardId;
  final String? passwordToSave;

  /// Returns the newly saved `statementId`, or `null` if dismissed.
  static Future<int?> show(
    BuildContext context, {
    required String fileName,
    required ParsedStatementResult result,
    required List<CreditCardEntry> cards,
    int? initialCardId,
    String? passwordToSave,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatementReviewSheet(
        fileName: fileName,
        result: result,
        cards: cards,
        initialCardId: initialCardId,
        passwordToSave: passwordToSave,
      ),
    );
  }

  @override
  ConsumerState<StatementReviewSheet> createState() =>
      _StatementReviewSheetState();
}

class _StatementReviewSheetState extends ConsumerState<StatementReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  late int? _selectedCardId;
  late TextEditingController _totalDueCtrl;
  late TextEditingController _minDueCtrl;
  late DateTime _statementDate;
  late DateTime _dueDate;
  bool _saving = false;
  bool _showDiagnostic = false;

  @override
  void initState() {
    super.initState();
    final matchedId = widget.initialCardId ?? widget.result.matchedCard?.cardId;
    _selectedCardId = widget.cards.any((c) => c.id == matchedId)
        ? matchedId
        : (widget.cards.isNotEmpty ? widget.cards.first.id : null);

    final h = widget.result.header;
    final defaultTotal = h.totalDue ??
        (widget.result.totalSpend - widget.result.totalCredits)
            .clamp(0.0, double.infinity);
    _totalDueCtrl = TextEditingController(
      text: defaultTotal > 0 ? defaultTotal.toStringAsFixed(2) : '',
    );
    _minDueCtrl = TextEditingController(
      text: h.minDue != null && h.minDue! > 0
          ? h.minDue!.toStringAsFixed(2)
          : '',
    );
    final now = DateTime.now();
    _statementDate = h.statementDate ?? now;
    _dueDate = h.dueDate ?? now.add(const Duration(days: 18));
  }

  @override
  void dispose() {
    _totalDueCtrl.dispose();
    _minDueCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDue}) async {
    final initial = isDue ? _dueDate : _statementDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isDue) {
        _dueDate = picked;
      } else {
        _statementDate = picked;
      }
    });
  }

  Future<void> _save() async {
    if (_selectedCardId == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final totalDue = FolioValidators.parseAmount(_totalDueCtrl.text);
      final minDue = FolioValidators.parseAmount(_minDueCtrl.text);
      final billingMonth = StatementTextUtils.billingMonthOf(_statementDate);
      final remindersEnabled = ref.read(appSettingsProvider).remindersEnabled;

      final h = widget.result.header;
      final stmtId = await ref
          .read(folioRepositoryProvider)
          .saveParsedStatementAndUpdateCard(
            cardId: _selectedCardId!,
            billingMonth: billingMonth,
            statementDate: _statementDate,
            dueDate: _dueDate,
            billingPeriodStart: h.billingPeriodStart,
            billingPeriodEnd: h.billingPeriodEnd,
            totalDue: totalDue,
            minDue: minDue,
            totalSpend: widget.result.totalSpend,
            totalCredits: widget.result.totalCredits,
            totalFees: widget.result.totalFees,
            previousDues: h.previousDues,
            paymentsCredits: h.paymentsCredits,
            purchasesDebit: h.purchasesDebit,
            financeCharges: h.financeCharges,
            availableCreditLimit: h.availableCreditLimit,
            availableCashLimit: h.availableCashLimit,
            rewardPoints: h.rewardPoints,
            creditLimitFromStatement: h.creditLimit,
            transactions: widget.result.transactions,
            savePdfPassword: widget.passwordToSave,
            remindersEnabled: remindersEnabled,
          );

      ref.read(selectedCardIdProvider.notifier).select(_selectedCardId);
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, stmtId);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final hasAlerts = result.alerts.isNotEmpty;
    final insets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.84,
        maxChildSize: 0.95,
        minChildSize: 0.55,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.folioBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Review Statement',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          widget.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    // Quick parsed metrics strip
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.folioElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.folioBorder),
                      ),
                      child: Row(
                        children: [
                          _MiniMetric(
                            label: 'TRANSACTIONS',
                            value: '${result.transactions.length}',
                          ),
                          _MiniMetric(
                            label: 'SPEND',
                            value: CurrencyFormatter.formatCompact(
                              result.totalSpend,
                            ),
                          ),
                          _MiniMetric(
                            label: 'CREDITS',
                            value: CurrencyFormatter.formatCompact(
                              result.totalCredits,
                            ),
                            color: FolioColors.emerald,
                          ),
                          _MiniMetric(
                            label: 'ALERTS',
                            value: '${result.alerts.length}',
                            color: hasAlerts
                                ? FolioColors.amber
                                : FolioColors.emerald,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Reconciliation badge against header PURCHASES/DEBIT
                    if (result.header.purchasesDebit != null) ...[
                      _ReconciliationBadge(result: result),
                      const SizedBox(height: 10),
                    ],

                    // Hidden GST / EMI interest warning when header FINANCE CHARGES is 0.00
                    if (result.hasHiddenEmiOrGstCharges) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: FolioColors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: FolioColors.amber.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 17,
                              color: FolioColors.amber,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Header Finance Charges show \u20B90.00, but line-item EMI interest or GST charges were found below.',
                                style: TextStyle(
                                  color: FolioColors.amber,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Extended HDFC summary fields preview
                    if (result.header.previousDues != null ||
                        result.header.availableCreditLimit != null ||
                        result.header.rewardPoints != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.folioSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.folioBorder),
                        ),
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 8,
                          children: [
                            if (result.header.previousDues != null)
                              _SummaryChip(
                                label: 'Prev Dues',
                                value: CurrencyFormatter.formatInr(
                                  result.header.previousDues!,
                                ),
                              ),
                            if (result.header.paymentsCredits != null)
                              _SummaryChip(
                                label: 'Payments',
                                value: CurrencyFormatter.formatInr(
                                  result.header.paymentsCredits!,
                                ),
                              ),
                            if (result.header.purchasesDebit != null)
                              _SummaryChip(
                                label: 'Purchases',
                                value: CurrencyFormatter.formatInr(
                                  result.header.purchasesDebit!,
                                ),
                              ),
                            if (result.header.availableCreditLimit != null)
                              _SummaryChip(
                                label: 'Avl Limit',
                                value: CurrencyFormatter.formatCompact(
                                  result.header.availableCreditLimit!,
                                ),
                              ),
                            if (result.header.rewardPoints != null)
                              _SummaryChip(
                                label: 'Rewards',
                                value: '${result.header.rewardPoints} pts',
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (hasAlerts) ...[
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: FolioColors.amber.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: FolioColors.amber.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 17,
                                  color: FolioColors.amber,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  '${result.alerts.length} fee or anomaly alert${result.alerts.length == 1 ? '' : 's'} detected',
                                  style: const TextStyle(
                                    color: FolioColors.amber,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            for (final alert in result.alerts.take(3))
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '\u2022 ${alert.title}: ${CurrencyFormatter.formatInr(alert.amount)}',
                                  style: TextStyle(
                                    color: context.folioTextPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    if (widget.cards.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: FolioColors.crimson.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Add at least one credit card first so this statement can be linked and saved.',
                          style: TextStyle(
                            color: FolioColors.crimson,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<int>(
                        initialValue: _selectedCardId,
                        decoration: InputDecoration(
                          labelText: 'Linked Credit Card',
                          helperText: result.matchedCard != null
                              ? 'Auto-matched by ${result.matchedCard!.reason}'
                              : 'Select the card this statement belongs to',
                        ),
                        items: widget.cards
                            .map(
                              (c) => DropdownMenuItem<int>(
                                value: c.id,
                                child: Text(
                                  '${c.bankName} ${c.cardName} (\u2022\u2022 ${c.last4})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCardId = v),
                      ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _totalDueCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Total Due (\u20B9)',
                              prefixText: '\u20B9 ',
                            ),
                            validator: (v) => FolioValidators.amount(
                              v,
                              label: 'total due',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _minDueCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Min Due (\u20B9)',
                              prefixText: '\u20B9 ',
                            ),
                            validator: (v) => FolioValidators.amount(
                              v,
                              label: 'min due',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _DatePickerTile(
                            label: 'Statement Date',
                            value: DueDateUtils.formatFull(_statementDate),
                            onTap: () => _pickDate(isDue: false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePickerTile(
                            label: 'Payment Due Date',
                            value: DueDateUtils.formatFull(_dueDate),
                            onTap: () => _pickDate(isDue: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    const SizedBox(height: 14),

                    // Collapsible RAM-only diagnostic viewer (never persisted)
                    if (result.diagnosticPreview != null) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: context.folioSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.folioBorder),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(
                                  () => _showDiagnostic = !_showDiagnostic,
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.terminal_rounded,
                                      size: 16,
                                      color: context.folioTextSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Inspect Parsed Text (RAM Only)',
                                        style: TextStyle(
                                          color: context.folioTextPrimary,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      _showDiagnostic
                                          ? Icons.expand_less_rounded
                                          : Icons.expand_more_rounded,
                                      size: 18,
                                      color: context.folioTextSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_showDiagnostic)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${result.pageCount}p \u00B7 ${result.charCount} chars \u00B7 mode: ${result.extractionMode}',
                                            style: TextStyle(
                                              color: context.folioTextMuted,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: () async {
                                            await Clipboard.setData(
                                              ClipboardData(
                                                text: result.diagnosticPreview!,
                                              ),
                                            );
                                            HapticFeedback.lightImpact();
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Diagnostic preview copied to clipboard.',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.copy_rounded,
                                            size: 14,
                                          ),
                                          label: const Text('Copy'),
                                          style: TextButton.styleFrom(
                                            visualDensity: VisualDensity.compact,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: double.infinity,
                                      constraints: const BoxConstraints(
                                        maxHeight: 200,
                                      ),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: context.folioElevated,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: SingleChildScrollView(
                                        child: SelectableText(
                                          result.diagnosticPreview!,
                                          style: TextStyle(
                                            color: context.folioTextSecondary,
                                            fontSize: 10.5,
                                            fontFamily: 'monospace',
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    FilledButton.icon(
                      onPressed:
                          (_saving || _selectedCardId == null) ? null : _save,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_rounded, size: 19),
                      label: Text(
                        _saving
                            ? 'Saving to Encrypted Vault\u2026'
                            : 'Save & Update Card',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Raw PDF bytes are discarded immediately after import.',
                        style: TextStyle(
                          color: context.folioTextMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReconciliationBadge extends StatelessWidget {
  const _ReconciliationBadge({required this.result});
  final ParsedStatementResult result;

  @override
  Widget build(BuildContext context) {
    final reconciled = result.isReconciled;
    final delta = result.purchasesDelta ?? 0;
    final color = reconciled ? FolioColors.emerald : FolioColors.amber;
    final label = reconciled
        ? 'Reconciled with Purchases/Debit (${CurrencyFormatter.formatInr(result.header.purchasesDebit!)})'
        : 'Purchases/Debit mismatch by ${CurrencyFormatter.formatInr(delta.abs())} \u2014 a row may have been missed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            reconciled ? Icons.verified_rounded : Icons.warning_amber_rounded,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: context.folioTextMuted,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: context.folioTextPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color ?? context.folioTextPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: context.folioTextMuted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: context.folioTextPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
