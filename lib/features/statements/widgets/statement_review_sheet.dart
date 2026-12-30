import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_bubble_switch.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/domain/billing_cycle_utils.dart';
import '../domain/statement_reconciler.dart';
import '../parser/card_matcher.dart';
import '../parser/statement_models.dart';
import '../parser/statement_text_utils.dart';

/// Crisp, reactive review bottom sheet shown after offline PDF parsing.
/// Watches [creditCardsProvider] so cold-start PDF intents never flash a false
/// "Add at least one credit card" banner while the encrypted vault initializes.
class StatementReviewSheet extends ConsumerStatefulWidget {
  const StatementReviewSheet({
    super.key,
    required this.fileName,
    required this.result,
    this.cards = const [],
    this.initialCardId,
    this.passwordToSave,
    this.extractedTextForMatching,
    this.onArchiveOnlyChanged,
  });

  final String fileName;
  final ParsedStatementResult result;
  final List<CreditCardEntry> cards;
  final int? initialCardId;
  final String? passwordToSave;
  final String? extractedTextForMatching;
  final ValueChanged<bool>? onArchiveOnlyChanged;

  /// Returns the newly saved `statementId`, or `null` if dismissed.
  static Future<int?> show(
    BuildContext context, {
    required String fileName,
    required ParsedStatementResult result,
    List<CreditCardEntry> cards = const [],
    int? initialCardId,
    String? passwordToSave,
    String? extractedTextForMatching,
    ValueChanged<bool>? onArchiveOnlyChanged,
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
        extractedTextForMatching: extractedTextForMatching,
        onArchiveOnlyChanged: onArchiveOnlyChanged,
      ),
    );
  }

  @override
  ConsumerState<StatementReviewSheet> createState() =>
      _StatementReviewSheetState();
}

class _StatementReviewSheetState extends ConsumerState<StatementReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedCardId;
  String? _matchReason;
  late TextEditingController _totalDueCtrl;
  late TextEditingController _minDueCtrl;
  late DateTime _statementDate;
  late DateTime _dueDate;
  bool _userEditedStatementDate = false;
  bool _userEditedDueDate = false;
  bool _userSelectedCard = false;
  bool _dueDateEstimated = false;
  bool _updateCurrentDueForHistorical = false;
  bool _saving = false;
  bool _showDiagnostic = false;
  int _lastAutoMatchCardCount = 0;

  @override
  void initState() {
    super.initState();
    final h = widget.result.header;
    _totalDueCtrl = TextEditingController(
      text: h.totalDue?.toStringAsFixed(2) ?? '',
    );
    _minDueCtrl = TextEditingController(
      text: h.minDue != null && h.minDue! > 0
          ? h.minDue!.toStringAsFixed(2)
          : '',
    );
    final now = DateTime.now();
    _statementDate = h.statementDate ?? now;
    _dueDate = h.dueDate ?? now.add(const Duration(days: 18));
    _matchReason = widget.result.matchedCard?.reason;

    if (widget.cards.isNotEmpty) {
      _applyCardMatch(widget.cards);
    }
  }

  void _applyCardMatch(List<CreditCardEntry> liveCards) {
    if (liveCards.isEmpty) return;

    int? targetId = _selectedCardId;
    String? reason = _matchReason;

    if (!_userSelectedCard) {
      final preferredId =
          widget.initialCardId ?? widget.result.matchedCard?.cardId;
      if (preferredId != null && liveCards.any((c) => c.id == preferredId)) {
        targetId = preferredId;
        reason = widget.result.matchedCard?.reason;
      } else {
        final candidates = liveCards
            .map(
              (c) => CardMatchCandidate(
                id: c.id,
                bankName: c.bankName,
                cardName: c.cardName,
                last4: c.last4,
              ),
            )
            .toList();
        final match = CardAutoMatcher.match(
          text:
              widget.extractedTextForMatching ??
              widget.result.diagnosticPreview ??
              '',
          header: widget.result.header,
          candidates: candidates,
          fileName: widget.fileName,
        );
        if (match != null) {
          targetId = match.cardId;
          reason = match.reason;
        } else {
          // Strict multi-card safety: never blindly default to cards.first.
          targetId = null;
          reason = null;
        }
      }
    } else if (targetId != null && !liveCards.any((c) => c.id == targetId)) {
      targetId = null;
    }

    _selectedCardId = targetId;
    _matchReason = reason;

    // When parsed.dueDate is null and the user hasn't edited the date manually,
    // estimate Payment Due Date from the linked card's saved (statementDay, dueDay)
    // anchored to the statement date (e.g., 20 Dec 2026 + dueDay 7 => 07 Jan 2027).
    if (widget.result.header.dueDate == null &&
        !_userEditedDueDate &&
        targetId != null) {
      final card = liveCards.where((c) => c.id == targetId).firstOrNull;
      if (card != null) {
        _dueDate = BillingCycleUtils.dueDateForStatement(
          statementDate: _statementDate,
          statementDay: card.statementDay,
          dueDay: card.dueDay,
        );
        _dueDateEstimated = true;
      }
    }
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
        _userEditedDueDate = true;
        _dueDateEstimated = false;
      } else {
        _statementDate = picked;
        _userEditedStatementDate = true;
      }
    });
  }

  bool _isSelectedCardHistorical(List<CreditCardEntry> liveCards) {
    if (_selectedCardId == null) return false;
    final card = liveCards.where((c) => c.id == _selectedCardId).firstOrNull;
    if (card == null) return false;
    return BillingCycleUtils.isHistoricalStatement(
      parsedStatementDate: _statementDate,
      parsedDueDate: _dueDate,
      card: card,
    );
  }

  Future<void> _save(List<CreditCardEntry> liveCards) async {
    if (_selectedCardId == null) return;
    if (!_formKey.currentState!.validate()) return;

    final isHistorical = _isSelectedCardHistorical(liveCards);
    final archiveOnly = isHistorical && !_updateCurrentDueForHistorical;
    widget.onArchiveOnlyChanged?.call(archiveOnly);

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
            updateStatementDay:
                h.statementDate != null || _userEditedStatementDate,
            updateDueDay: h.dueDate != null || _userEditedDueDate,
            archiveOnly: archiveOnly,
            forceUpdateActiveCycle:
                isHistorical && _updateCurrentDueForHistorical,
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

    final cardsAsync = ref.watch(creditCardsProvider);
    final isLoadingCards = cardsAsync.isLoading && widget.cards.isEmpty;
    final liveCards = cardsAsync.hasValue
        ? (cardsAsync.value ?? const <CreditCardEntry>[])
        : widget.cards;

    if (liveCards.isNotEmpty) {
      final invalidSelection =
          _selectedCardId != null &&
          !liveCards.any((c) => c.id == _selectedCardId);
      final cardsListChanged = liveCards.length != _lastAutoMatchCardCount;
      if (invalidSelection ||
          (!_userSelectedCard && _selectedCardId == null && cardsListChanged)) {
        _lastAutoMatchCardCount = liveCards.length;
        _applyCardMatch(liveCards);
      } else if (result.header.dueDate == null &&
          !_dueDateEstimated &&
          !_userEditedDueDate &&
          _selectedCardId != null) {
        _applyCardMatch(liveCards);
      }
    }

    final isHistorical = _isSelectedCardHistorical(liveCards);
    final archiveOnlyMode = isHistorical && !_updateCurrentDueForHistorical;
    final unbilledForCard = _selectedCardId == null
        ? const <CardTransactionEntry>[]
        : (ref.watch(unbilledTransactionsProvider).value ?? const [])
              .where((t) => t.cardId == _selectedCardId)
              .toList();
    final possibleDuplicates = _selectedCardId == null
        ? const <PossibleDuplicate>[]
        : StatementReconciler.reconcile(
            unbilledTransactions: unbilledForCard,
            parsedPdfTransactions: result.transactions,
          ).possibleDuplicates;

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
                color: context.folioBorderFocused,
                borderRadius: BorderRadius.circular(FolioRadius.pill),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FolioSpacing.lg,
                FolioSpacing.sm,
                FolioSpacing.sm,
                FolioSpacing.xs,
              ),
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
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    FolioSpacing.lg,
                    FolioSpacing.xs,
                    FolioSpacing.lg,
                    FolioSpacing.xl,
                  ),
                  children: [
                    // Quick parsed metrics strip
                    Container(
                      padding: const EdgeInsets.all(FolioSpacing.md),
                      decoration: BoxDecoration(
                        color: context.folioSurface2,
                        borderRadius: BorderRadius.circular(FolioRadius.md),
                        border: Border.all(
                          color: context.folioBorder,
                          width: FolioBorders.hairline,
                        ),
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
                            color: context.folioSuccess,
                          ),
                          _MiniMetric(
                            label: 'ALERTS',
                            value: '${result.alerts.length}',
                            color: hasAlerts
                                ? context.folioWarning
                                : context.folioSuccess,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: FolioSpacing.sm),

                    // Reconciliation badge against header PURCHASES/DEBIT
                    if (result.header.purchasesDebit != null) ...[
                      _ReconciliationBadge(result: result),
                      const SizedBox(height: FolioSpacing.sm),
                    ],
                    if (possibleDuplicates.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(FolioSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.folioWarning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(FolioRadius.sm),
                          border: Border.all(
                            color: context.folioWarning.withValues(alpha: 0.35),
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Text(
                          '${possibleDuplicates.length} possible SMS/PDF overlap${possibleDuplicates.length == 1 ? '' : 's'} detected with adjacent dates or different merchant names. Both remain kept until you review them.',
                          style: TextStyle(
                            color: context.folioWarning,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: FolioSpacing.sm),
                    ],

                    // Hidden GST / EMI interest warning when header FINANCE CHARGES is 0.00
                    if (result.hasHiddenEmiOrGstCharges) ...[
                      Container(
                        padding: const EdgeInsets.all(FolioSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.folioWarning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(FolioRadius.sm),
                          border: Border.all(
                            color: context.folioWarning.withValues(alpha: 0.35),
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              LucideIcons.info,
                              size: 16,
                              color: context.folioWarning,
                            ),
                            const SizedBox(width: FolioSpacing.xs),
                            Expanded(
                              child: Text(
                                'Header Finance Charges show \u20B90.00, but line-item EMI interest or GST charges were found below.',
                                style: TextStyle(
                                  color: context.folioWarning,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: FolioSpacing.sm),
                    ],

                    // Extended HDFC summary fields preview
                    if (result.header.previousDues != null ||
                        result.header.availableCreditLimit != null ||
                        result.header.rewardPoints != null) ...[
                      Container(
                        padding: const EdgeInsets.all(FolioSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.folioSurface1,
                          borderRadius: BorderRadius.circular(FolioRadius.sm),
                          border: Border.all(
                            color: context.folioBorder,
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Wrap(
                          spacing: FolioSpacing.md,
                          runSpacing: FolioSpacing.xs,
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
                      const SizedBox(height: FolioSpacing.sm),
                    ],

                    if (hasAlerts) ...[
                      Container(
                        padding: const EdgeInsets.all(FolioSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.folioWarning.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(FolioRadius.sm),
                          border: Border.all(
                            color: context.folioWarning.withValues(alpha: 0.30),
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.triangleAlert,
                                  size: 16,
                                  color: context.folioWarning,
                                ),
                                const SizedBox(width: FolioSpacing.xs),
                                Text(
                                  '${result.alerts.length} fee or anomaly alert${result.alerts.length == 1 ? '' : 's'} detected',
                                  style: TextStyle(
                                    color: context.folioWarning,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ).tabular,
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

                    if (isLoadingCards)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.folioElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.folioBorder),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Loading your saved cards\u2026',
                              style: TextStyle(
                                color: context.folioTextSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (liveCards.isEmpty)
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
                        key: ValueKey(
                          'card_dd_${liveCards.length}_$_selectedCardId',
                        ),
                        initialValue: _selectedCardId,
                        hint: const Text('Select a credit card'),
                        decoration: InputDecoration(
                          labelText: 'Linked Credit Card',
                          helperText: _matchReason != null
                              ? 'Auto-matched by $_matchReason'
                              : (_selectedCardId == null
                                    ? 'No exact card last4 matched \u2014 select the card explicitly'
                                    : 'Select the card this statement belongs to'),
                        ),
                        items: liveCards
                            .map(
                              (c) => DropdownMenuItem<int>(
                                value: c.id,
                                child: Text(
                                  '${c.bankName} ${c.cardName} (\u2022\u2022 ${c.last4})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _selectedCardId = v;
                            _userSelectedCard = true;
                            _updateCurrentDueForHistorical = false;
                            if (result.header.dueDate == null &&
                                !_userEditedDueDate &&
                                v != null) {
                              final card = liveCards
                                  .where((c) => c.id == v)
                                  .firstOrNull;
                              if (card != null) {
                                _dueDate =
                                    BillingCycleUtils.dueDateForStatement(
                                      statementDate: _statementDate,
                                      statementDay: card.statementDay,
                                      dueDay: card.dueDay,
                                    );
                                _dueDateEstimated = true;
                              }
                            }
                          });
                        },
                      ),
                    if (isHistorical) ...[
                      const SizedBox(height: FolioSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(FolioSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.folioWarning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(FolioRadius.sm),
                          border: Border.all(
                            color: context.folioWarning.withValues(alpha: 0.35),
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  LucideIcons.history,
                                  size: 16,
                                  color: context.folioWarning,
                                ),
                                const SizedBox(width: FolioSpacing.xs),
                                Expanded(
                                  child: Text(
                                    'Older statement detected \u2014 archive only (won\u2019t change current bill)',
                                    style: TextStyle(
                                      color: context.folioWarning,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: FolioSpacing.xs),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Also update current card due',
                                    style: TextStyle(
                                      color: context.folioTextPrimary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                FolioBubbleSwitch(
                                  value: _updateCurrentDueForHistorical,
                                  onChanged: (v) {
                                    setState(
                                      () => _updateCurrentDueForHistorical = v,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Enter the statement total'
                                : FolioValidators.amount(v, label: 'total due'),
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
                            validator: (v) =>
                                FolioValidators.amount(v, label: 'min due'),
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
                    if (_dueDateEstimated) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Estimated from card due day \u2014 please verify.',
                        style: TextStyle(
                          color: FolioColors.amber,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),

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
                                      LucideIcons.terminal,
                                      size: 16,
                                      color: context.folioTextSecondary,
                                    ),
                                    const SizedBox(width: FolioSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        'Inspect Parsed Text (RAM Only)',
                                        style: TextStyle(
                                          color: context.folioTextPrimary,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      _showDiagnostic
                                          ? LucideIcons.chevronUp
                                          : LucideIcons.chevronDown,
                                      size: 17,
                                      color: context.folioTextSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_showDiagnostic)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  FolioSpacing.sm,
                                  0,
                                  FolioSpacing.sm,
                                  FolioSpacing.sm,
                                ),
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
                                            ).tabular,
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: () async {
                                            await Clipboard.setData(
                                              ClipboardData(
                                                text: result.diagnosticPreview!,
                                              ),
                                            );
                                            if (context.mounted) {
                                              FolioToast.success(
                                                context,
                                                'Diagnostic preview copied to clipboard.',
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            LucideIcons.copy,
                                            size: 14,
                                          ),
                                          label: const Text('Copy'),
                                          style: TextButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: double.infinity,
                                      constraints: const BoxConstraints(
                                        maxHeight: 200,
                                      ),
                                      padding: const EdgeInsets.all(
                                        FolioSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.folioSurface2,
                                        borderRadius: BorderRadius.circular(
                                          FolioRadius.xs,
                                        ),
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
                      const SizedBox(height: FolioSpacing.md),
                    ],

                    FolioPressScale(
                      enabled: !(_saving || _selectedCardId == null),
                      child: FilledButton.icon(
                        onPressed: (_saving || _selectedCardId == null)
                            ? null
                            : () => _save(liveCards),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: FolioSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(FolioRadius.sm),
                          ),
                        ),
                        icon: Icon(
                          archiveOnlyMode
                              ? LucideIcons.archive
                              : LucideIcons.circleCheck,
                          size: 18,
                        ),
                        label: Text(
                          _saving
                              ? 'Saving to Encrypted Vault\u2026'
                              : (archiveOnlyMode
                                    ? 'Archive Statement'
                                    : 'Save & Update Card'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: FolioSpacing.xs),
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
    final color = reconciled ? context.folioSuccess : context.folioWarning;
    final label = reconciled
        ? 'Reconciled with Purchases/Debit (${CurrencyFormatter.formatInr(result.header.purchasesDebit!)})'
        : 'Purchases/Debit mismatch by ${CurrencyFormatter.formatInr(delta.abs())} \u2014 a row may have been missed';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FolioSpacing.sm,
        vertical: FolioSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(FolioRadius.sm),
        border: Border.all(
          color: color.withValues(alpha: 0.30),
          width: FolioBorders.hairline,
        ),
      ),
      child: Row(
        children: [
          Icon(
            reconciled ? LucideIcons.badgeCheck : LucideIcons.triangleAlert,
            size: 16,
            color: color,
          ),
          const SizedBox(width: FolioSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ).tabular,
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
            fontWeight: FontWeight.w600,
            letterSpacing: FolioTypography.trackingPx(
              9.5,
              FolioTypography.microLabelTrackingEm,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: context.folioTextPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ).tabular,
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value, this.color});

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
              fontWeight: FontWeight.w700,
            ).tabular,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: context.folioTextMuted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: FolioTypography.trackingPx(
                9,
                FolioTypography.microLabelTrackingEm,
              ),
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
      borderRadius: BorderRadius.circular(FolioRadius.sm),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(LucideIcons.calendar, size: 15),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: context.folioTextPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ).tabular,
        ),
      ),
    );
  }
}
