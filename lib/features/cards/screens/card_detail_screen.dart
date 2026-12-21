import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../statements/parser/statement_text_utils.dart';
import '../../statements/screens/statement_overview_screen.dart';
import '../../statements/statement_import_coordinator.dart';
import '../domain/billing_cycle_utils.dart';
import '../skins/procedural_card_widget.dart';
import '../skins/tilt_card_wrapper.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/log_spend_sheet.dart';
import '../widgets/upi_pay_sheet.dart';

/// Hero-expanded credit card detail view with utilization bar, billing cycle
/// info, quick partial/full payment, and encrypted payment-history timeline.
class CardDetailScreen extends ConsumerWidget {
  const CardDetailScreen({super.key, required this.cardId});

  final int cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(creditCardsProvider).value ?? const [];
    final card = cards.cast<CreditCardEntry?>().firstWhere(
          (c) => c?.id == cardId,
          orElse: () => null,
        );
    final remindersEnabled = ref.watch(appSettingsProvider).remindersEnabled;

    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Card not found')),
      );
    }

    final historyAsync = ref.watch(
      paymentHistoryProvider((entityType: 'card', entityId: card.id)),
    );
    final statementsAsync = ref.watch(cardStatementsProvider(card.id));
    final cardTxs = ref.watch(cardTransactionsProvider(card.id)).value ?? const [];
    final unbilledTxs = cardTxs.where((t) => t.statementId == null).toList();
    final unbilledTotal = unbilledTxs
        .fold<double>(0, (s, t) => s + (t.isCredit ? -t.amount : t.amount))
        .clamp(0.0, double.infinity);

    final cycle = BillingCycleUtils.compute(
      statementDay: card.statementDay,
      dueDay: card.dueDay,
    );
    final remaining = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    final hasLiveLimit = card.availableLimit != null && card.creditLimit > 0;
    final blockedLimit = hasLiveLimit
        ? (card.creditLimit - card.availableLimit!).clamp(0.0, card.creditLimit)
        : (remaining + unbilledTotal);
    final includesEmiPrincipal =
        hasLiveLimit && blockedLimit > (remaining + unbilledTotal + 100);
    final utilization = card.creditLimit > 0
        ? (blockedLimit / card.creditLimit).clamp(0.0, 1.0)
        : 0.0;
    final utilColor = utilization > 0.7
        ? FolioColors.crimson
        : (utilization >= 0.3 ? FolioColors.amber : FolioColors.emerald);
    final latestStmt = statementsAsync.value?.isNotEmpty == true
        ? statementsAsync.value!.first
        : null;
    final hasCurrentCycleStmt = latestStmt != null &&
        !latestStmt.statementDate.isBefore(
          cycle.lastStatementDate.subtract(const Duration(days: 5)),
        );
    final stmtDate = hasCurrentCycleStmt
        ? latestStmt.statementDate
        : cycle.lastStatementDate;
    final validImportedDue = !card.isPaidThisCycle &&
        hasCurrentCycleStmt &&
        !latestStmt.dueDate.isBefore(stmtDate) &&
        latestStmt.dueDate.difference(stmtDate).inDays <= 60;
    final dueDate =
        validImportedDue ? latestStmt.dueDate : cycle.activeCycleDueDate;

    return Scaffold(
      appBar: AppBar(
        title: Text('${card.bankName} ${card.cardName}'),
        actions: [
          IconButton(
            tooltip: 'Edit Card',
            onPressed: () {
              HapticFeedback.lightImpact();
              CardFormSheet.show(context, existing: card);
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete Card',
            onPressed: () => _confirmDelete(context, ref, card),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        physics: const BouncingScrollPhysics(),
        children: [
          TiltCardWrapper(
            builder: (context, tiltX, tiltY) {
              return Hero(
                tag: 'credit_card_${card.id}',
                child: Material(
                  type: MaterialType.transparency,
                  child: ProceduralCardWidget(
                    skinId: card.skinId,
                    headerTitle: card.bankName,
                    subtitle: card.cardName,
                    last4: card.last4,
                    network: card.network,
                    badgeText: card.isPaidThisCycle ? 'PAID' : null,
                    badgeColor: FolioColors.emerald,
                    tiltX: tiltX,
                    tiltY: tiltY,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Cycle & Due snapshot grid
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'BILLED DUE',
                  value: CurrencyFormatter.formatInr(remaining),
                  valueColor:
                      card.isPaidThisCycle ? FolioColors.emerald : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'UNBILLED THIS CYCLE',
                  value: CurrencyFormatter.formatInr(unbilledTotal),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'MINIMUM DUE',
                  value: CurrencyFormatter.formatInr(card.minDue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'NEXT BILL',
                  value:
                      'In ${cycle.daysUntilNextStatement} day${cycle.daysUntilNextStatement == 1 ? '' : 's'}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'STATEMENT DATE',
                  value: DueDateUtils.formatFull(stmtDate),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'DUE DATE',
                  value: DueDateUtils.formatFull(dueDate),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Total Blocked Limit & Credit utilization card
          if (card.creditLimit > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.folioSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.folioBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'TOTAL BLOCKED LIMIT',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(utilization * 100).toStringAsFixed(1)}% of ${CurrencyFormatter.formatCompact(card.creditLimit)}',
                        style: TextStyle(
                          color: utilColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          CurrencyFormatter.formatInr(blockedLimit),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (card.availableLimit != null)
                        Text(
                          'Avl ${CurrencyFormatter.formatInr(card.availableLimit!)}',
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: utilization,
                      minHeight: 7,
                      backgroundColor: context.folioElevated,
                      valueColor: AlwaysStoppedAnimation<Color>(utilColor),
                    ),
                  ),
                  if (includesEmiPrincipal) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Blocked limit exceeds Billed + Unbilled \u2014 likely includes active EMI principal.',
                      style: TextStyle(
                        color: context.folioTextMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: card.isPaidThisCycle
                      ? null
                      : () => _showPartialPaymentDialog(
                            context,
                            ref,
                            card,
                            remindersEnabled,
                          ),
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: const Text('Log Partial'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    ref.read(folioRepositoryProvider).toggleCardPaid(
                          card,
                          markPaid: !card.isPaidThisCycle,
                          remindersEnabled: remindersEnabled,
                        );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: card.isPaidThisCycle
                        ? context.folioElevated
                        : FolioColors.emerald,
                    foregroundColor: card.isPaidThisCycle
                        ? context.folioTextPrimary
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    card.isPaidThisCycle
                        ? Icons.undo_rounded
                        : Icons.check_circle_rounded,
                    size: 18,
                  ),
                  label: Text(card.isPaidThisCycle ? 'Mark Unpaid' : 'Mark Paid'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Log Spend, UPI Quick-Pay & Import Statement PDF quick actions
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    LogSpendSheet.show(context, card: card);
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Log Spend'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (!card.isPaidThisCycle && remaining > 0) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      UpiPaySheet.show(
                        context,
                        card: card,
                        remainingAmount: remaining,
                      );
                    },
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: const Text('UPI Pay'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    StatementImportCoordinator.pickAndImport(
                      context,
                      ref,
                      preselectedCard: card,
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('PDF'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (unbilledTxs.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'UNBILLED SPENDS (${unbilledTxs.length})',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.2,
                  ),
            ),
            const SizedBox(height: 8),
            for (final tx in unbilledTxs)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: context.folioSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.folioBorder),
                ),
                child: ListTile(
                  dense: true,
                  title: Text(
                    tx.merchant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${DueDateUtils.formatShort(tx.txDate)} \u00B7 ${tx.category} \u00B7 ${tx.source.toUpperCase()}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${tx.isCredit ? '+' : ''}${CurrencyFormatter.formatInr(tx.amount)}',
                        style: TextStyle(
                          color: tx.isCredit
                              ? FolioColors.emerald
                              : context.folioTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Delete',
                        icon: const Icon(Icons.close_rounded, size: 16),
                        onPressed: () => ref
                            .read(folioRepositoryProvider)
                            .deleteCardTransaction(tx.id),
                      ),
                    ],
                  ),
                ),
              ),
          ],

          if (card.pdfPassword != null && card.pdfPassword!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  await ref
                      .read(folioRepositoryProvider)
                      .saveCardPdfPassword(card.id, null);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Saved PDF password removed.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.lock_reset_rounded, size: 15),
                label: const Text('Clear saved PDF password'),
              ),
            ),
          ],

          const SizedBox(height: 16),
          Text(
            'PARSED STATEMENTS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          statementsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (stmts) {
              if (stmts.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Text(
                    'Import a PDF statement (or share it from Gmail) to analyze spend, categories, and hidden fees offline.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              }
              return Column(
                children: [
                  for (final stmt in stmts)
                    Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      decoration: BoxDecoration(
                        color: context.folioSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.folioBorder),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: Icon(
                          stmt.totalFees > 0
                              ? Icons.warning_amber_rounded
                              : Icons.description_outlined,
                          color: stmt.totalFees > 0
                              ? FolioColors.amber
                              : context.folioAccent,
                        ),
                        title: Text(
                          '${StatementTextUtils.monthNameFromBillingMonth(stmt.billingMonth)} ${stmt.billingMonth.split('-').first}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Spend ${CurrencyFormatter.formatInr(stmt.totalSpend)}'
                          '${stmt.totalFees > 0 ? ' \u00B7 Fees ${CurrencyFormatter.formatInr(stmt.totalFees)}' : ''}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => StatementOverviewScreen(
                                statementId: stmt.id,
                                cardId: card.id,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          Text(
            'PAYMENT HISTORY',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (entries) {
              if (entries.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Text(
                    'No payments logged yet for this card.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }
              return Column(
                children: entries
                    .map(
                      (entry) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.folioSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.folioBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color:
                                    FolioColors.emerald.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: FolioColors.emerald,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.note.isEmpty
                                        ? 'Payment recorded'
                                        : entry.note,
                                    style: TextStyle(
                                      color: context.folioTextPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    DueDateUtils.formatFull(entry.paidAt),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatInr(entry.amount),
                              style: const TextStyle(
                                color: FolioColors.emerald,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showPartialPaymentDialog(
    BuildContext context,
    WidgetRef ref,
    CreditCardEntry card,
    bool remindersEnabled,
  ) async {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController(text: 'Partial payment');
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Partial Payment'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountCtrl,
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
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Record'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      await ref.read(folioRepositoryProvider).recordCardPartialPayment(
            card,
            amount: FolioValidators.parseAmount(amountCtrl.text),
            remindersEnabled: remindersEnabled,
            note: noteCtrl.text.trim(),
          );
    }
    amountCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CreditCardEntry card,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Card?'),
        content: Text(
          'Remove ${card.bankName} ${card.cardName} (\u2022\u2022 ${card.last4}) and its payment history from your vault?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FolioColors.crimson),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await ref.read(folioRepositoryProvider).deleteCard(card.id);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? context.folioTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
