import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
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
    final cardTxs =
        ref.watch(cardTransactionsProvider(card.id)).value ?? const [];
    final unbilledTxs = cardTxs.where((t) => t.statementId == null && BillingCycleUtils.isUnbilledSpendDate(card,t.txDate)).toList();
    final unbilledTotal = unbilledTxs
        .fold<double>(0, (s, t) => s + (t.isCredit ? -t.amount : t.amount))
        .clamp(0.0, double.infinity);

    final latestStmt = statementsAsync.value?.isNotEmpty == true
        ? statementsAsync.value!.first
        : null;
    final cycleStatus = BillingCycleUtils.resolveCardCycle(
      card,
      latestStatement: latestStmt,
    );
    final remaining = cycleStatus.remainingDue;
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
        ? context.folioError
        : (utilization >= 0.3 ? context.folioWarning : context.folioSuccess);
    final stmtDate = cycleStatus.statementDate;
    final dueDate = cycleStatus.dueDate;
    final sourcePill = switch (cycleStatus.billSource.toLowerCase()) {
      'pdf' => 'PDF',
      'sms' => 'SMS',
      'manual' => 'MANUAL',
      _ => 'EST',
    };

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
            icon: const Icon(LucideIcons.pencil, size: 19),
          ),
          IconButton(
            tooltip: 'Delete Card',
            onPressed: () => _confirmDelete(context, ref, card),
            icon: const Icon(LucideIcons.trash2, size: 19),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          FolioSpacing.lg,
          FolioSpacing.sm,
          FolioSpacing.lg,
          FolioSpacing.xxl,
        ),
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
                    badgeText: cycleStatus.badgeLabel,
                    badgeColor: cycleStatus.isPaid
                        ? FolioColors.emerald
                        : (cycleStatus.urgency == DueUrgency.critical
                            ? FolioColors.crimson
                            : (cycleStatus.urgency == DueUrgency.warning
                                ? FolioColors.amber
                                : null)),
                    tiltX: tiltX,
                    tiltY: tiltY,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: FolioSpacing.lg),

          // Cycle & Due snapshot grid
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: cycleStatus.isOverdue
                      ? 'BILLED DUE \u00B7 OVERDUE'
                      : 'BILLED DUE',
                  value: CurrencyFormatter.formatInr(remaining),
                  valueColor: cycleStatus.isPaid
                      ? context.folioSuccess
                      : (cycleStatus.isOverdue ? context.folioError : null),
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: _StatTile(
                  label: 'UNBILLED THIS CYCLE',
                  value: CurrencyFormatter.formatInr(unbilledTotal),
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'MINIMUM DUE',
                  value: CurrencyFormatter.formatInr(card.minDue),
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: _StatTile(
                  label: cycleStatus.isPaid ? 'STATUS' : 'NEXT BILL',
                  value: cycleStatus.isPaid
                      ? 'Paid \u00B7 In ${cycleStatus.daysUntilNextStatement}d'
                      : 'In ${cycleStatus.daysUntilNextStatement} day${cycleStatus.daysUntilNextStatement == 1 ? '' : 's'}',
                  valueColor: cycleStatus.isPaid ? context.folioSuccess : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'STATEMENT DATE',
                  trailingBadge: sourcePill,
                  value: DueDateUtils.formatFull(stmtDate),
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: _StatTile(
                  label: cycleStatus.isOverdue
                      ? 'OVERDUE BY ${cycleStatus.daysOverdue} DAY${cycleStatus.daysOverdue == 1 ? '' : 'S'}'
                      : 'DUE DATE',
                  value: DueDateUtils.formatFull(dueDate),
                  valueColor: cycleStatus.isOverdue ? context.folioError : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.md),

          // Total Blocked Limit & Credit utilization card
          if (card.creditLimit > 0) ...[
            Container(
              padding: const EdgeInsets.all(FolioSpacing.md),
              decoration: BoxDecoration(
                color: context.folioSurface1,
                borderRadius: BorderRadius.circular(FolioRadius.lg),
                border: Border.all(
                  color: context.folioBorder,
                  width: FolioBorders.hairline,
                ),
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
                      const SizedBox(width: FolioSpacing.xs),
                      Text(
                        '${(utilization * 100).toStringAsFixed(1)}% of ${CurrencyFormatter.formatCompact(card.creditLimit)}',
                        style: TextStyle(
                          color: utilColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ).tabular,
                      ),
                    ],
                  ),
                  const SizedBox(height: FolioSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          CurrencyFormatter.formatInr(blockedLimit),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ).tabular,
                        ),
                      ),
                      if (card.availableLimit != null)
                        Text(
                          'Avl ${CurrencyFormatter.formatInr(card.availableLimit!)}',
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ).tabular,
                        ),
                    ],
                  ),
                  const SizedBox(height: FolioSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(FolioRadius.pill),
                    child: LinearProgressIndicator(
                      value: utilization,
                      minHeight: 4,
                      backgroundColor: context.folioSurface2,
                      valueColor: AlwaysStoppedAnimation<Color>(utilColor),
                    ),
                  ),
                  if (includesEmiPrincipal) ...[
                    const SizedBox(height: FolioSpacing.xs),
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
            const SizedBox(height: FolioSpacing.md),
          ],

          // Primary Actions
          Row(
            children: [
              Expanded(
                child: FolioBubbleTap(
                  enabled: !card.isPaidThisCycle,
                  child: OutlinedButton.icon(
                    onPressed: card.isPaidThisCycle
                        ? null
                        : () => _showPartialPaymentDialog(
                              context,
                              ref,
                              card,
                              remindersEnabled,
                            ),
                    icon: const Icon(LucideIcons.banknote, size: 17),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Log Partial'),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.sm,
                        horizontal: FolioSpacing.xs,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: FolioBubbleTap(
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
                          ? context.folioSurface2
                          : context.folioPrimaryCta,
                      foregroundColor: card.isPaidThisCycle
                          ? context.folioTextPrimary
                          : context.folioOnPrimaryCta,
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.sm,
                        horizontal: FolioSpacing.xs,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
                    ),
                    icon: Icon(
                      card.isPaidThisCycle
                          ? LucideIcons.undo2
                          : LucideIcons.circleCheck,
                      size: 17,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        card.isPaidThisCycle ? 'Mark Unpaid' : 'Mark Paid',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.sm),

          // Log Spend, UPI Quick-Pay & Import Statement PDF quick actions
          Row(
            children: [
              Expanded(
                child: FolioBubbleTap(
                  child: FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      LogSpendSheet.show(context, card: card);
                    },
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Log Spend'),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.folioSurface2,
                      foregroundColor: context.folioTextPrimary,
                      side: BorderSide(
                        color: context.folioGlassBorder,
                        width: FolioBorders.hairline,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.sm,
                        horizontal: FolioSpacing.xs,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
                    ),
                  ),
                ),
              ),
              if (!card.isPaidThisCycle && remaining > 0) ...[
                const SizedBox(width: FolioSpacing.xs),
                Expanded(
                  child: FolioBubbleTap(
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        UpiPaySheet.show(
                          context,
                          card: card,
                          remainingAmount: remaining,
                        );
                      },
                      icon: Icon(
                        LucideIcons.zap,
                        size: 16,
                        color: context.folioChampagne,
                      ),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('UPI Pay'),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.folioSurface2,
                        foregroundColor: context.folioTextPrimary,
                        side: BorderSide(
                          color: context.folioGlassBorder,
                          width: FolioBorders.hairline,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: FolioSpacing.sm,
                          horizontal: FolioSpacing.xs,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FolioRadius.pill),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: FolioSpacing.xs),
              Expanded(
                child: FolioBubbleTap(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      StatementImportCoordinator.pickAndImport(
                        context,
                        ref,
                        preselectedCard: card,
                      );
                    },
                    icon: const Icon(LucideIcons.fileUp, size: 16),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('PDF'),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.sm,
                        horizontal: FolioSpacing.xs,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (unbilledTxs.isNotEmpty) ...[
            const SizedBox(height: FolioSpacing.lg),
            Text(
              'UNBILLED SPENDS (${unbilledTxs.length})',
              style: Theme.of(context).textTheme.labelSmall?.tabular,
            ),
            const SizedBox(height: FolioSpacing.xs),
            for (final tx in unbilledTxs)
              Container(
                margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
                decoration: BoxDecoration(
                  color: context.folioSurface1,
                  borderRadius: BorderRadius.circular(FolioRadius.md),
                  border: Border.all(
                    color: context.folioBorder,
                    width: FolioBorders.hairline,
                  ),
                ),
                child: ListTile(
                  dense: true,
                  title: Text(
                    tx.merchant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${DueDateUtils.formatShort(tx.txDate)} \u00B7 ${tx.category} \u00B7 ${tx.source.toUpperCase()}',
                    style: Theme.of(context).textTheme.bodySmall?.tabular,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${tx.isCredit ? '+' : ''}${CurrencyFormatter.formatInr(tx.amount)}',
                        style: TextStyle(
                          color: tx.isCredit
                              ? context.folioSuccess
                              : context.folioTextPrimary,
                          fontWeight: FontWeight.w700,
                        ).tabular,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Delete',
                        icon: const Icon(LucideIcons.x, size: 16),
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
            const SizedBox(height: FolioSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  await ref
                      .read(folioRepositoryProvider)
                      .saveCardPdfPassword(card.id, null);
                  if (context.mounted) {
                    FolioToast.success(context, 'Saved PDF password removed.');
                  }
                },
                icon: const Icon(LucideIcons.keyRound, size: 15),
                label: const Text('Clear saved PDF password'),
              ),
            ),
          ],

          const SizedBox(height: FolioSpacing.lg),
          Text(
            'PAYMENTS THIS CYCLE',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: FolioSpacing.sm),
          historyAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (entries) {
              final cyclePayments =
                  BillingCycleUtils.paymentsForCurrentCycle(card, entries);
              if (cyclePayments.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(FolioSpacing.md),
                  decoration: BoxDecoration(
                    color: context.folioSurface1,
                    borderRadius: BorderRadius.circular(FolioRadius.md),
                    border: Border.all(
                      color: context.folioBorder,
                      width: FolioBorders.hairline,
                    ),
                  ),
                  child: Text(
                    'No payments applied this cycle.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              }
              return Column(
                children: [
                  for (final entry in cyclePayments)
                    _CyclePaymentRow(
                      entry: entry,
                      onRevert: () async {
                        HapticFeedback.mediumImpact();
                        final reverted = await ref
                            .read(folioRepositoryProvider)
                            .revertCardPayment(
                              entry.id,
                              remindersEnabled: remindersEnabled,
                            );
                        if (reverted && context.mounted) {
                          FolioToast.info(
                            context,
                            'Payment reverted \u2014 remaining due updated.',
                          );
                        }
                      },
                    ),
                ],
              );
            },
          ),

          const SizedBox(height: FolioSpacing.lg),
          Text(
            'PARSED STATEMENTS',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: FolioSpacing.sm),
          statementsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (stmts) {
              if (stmts.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(FolioSpacing.md),
                  decoration: BoxDecoration(
                    color: context.folioSurface1,
                    borderRadius: BorderRadius.circular(FolioRadius.md),
                    border: Border.all(
                      color: context.folioBorder,
                      width: FolioBorders.hairline,
                    ),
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
                      margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
                      decoration: BoxDecoration(
                        color: context.folioSurface1,
                        borderRadius: BorderRadius.circular(FolioRadius.md),
                        border: Border.all(
                          color: context.folioBorder,
                          width: FolioBorders.hairline,
                        ),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FolioRadius.md),
                        ),
                        leading: Icon(
                          stmt.totalFees > 0
                              ? LucideIcons.triangleAlert
                              : LucideIcons.fileText,
                          size: 19,
                          color: stmt.totalFees > 0
                              ? context.folioWarning
                              : context.folioAccent,
                        ),
                        title: Text(
                          '${StatementTextUtils.monthNameFromBillingMonth(stmt.billingMonth)} ${stmt.billingMonth.split('-').first}',
                          style: const TextStyle(fontWeight: FontWeight.w600)
                              .tabular,
                        ),
                        subtitle: Text(
                          'Spend ${CurrencyFormatter.formatInr(stmt.totalSpend)}'
                          '${stmt.totalFees > 0 ? ' \u00B7 Fees ${CurrencyFormatter.formatInr(stmt.totalFees)}' : ''}',
                          style: Theme.of(context).textTheme.bodySmall?.tabular,
                        ),
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: context.folioTextMuted,
                        ),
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
          const SizedBox(height: FolioSpacing.xl),

          Text(
            'PAYMENT HISTORY',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: FolioSpacing.sm),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (entries) {
              if (entries.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(FolioSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.folioSurface1,
                    borderRadius: BorderRadius.circular(FolioRadius.md),
                    border: Border.all(
                      color: context.folioBorder,
                      width: FolioBorders.hairline,
                    ),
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
                        margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
                        padding: const EdgeInsets.all(FolioSpacing.md),
                        decoration: BoxDecoration(
                          color: context.folioSurface1,
                          borderRadius: BorderRadius.circular(FolioRadius.md),
                          border: Border.all(
                            color: context.folioBorder,
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: context.folioSuccess
                                    .withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                LucideIcons.check,
                                size: 17,
                                color: context.folioSuccess,
                              ),
                            ),
                            const SizedBox(width: FolioSpacing.sm),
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
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.tabular,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatInr(entry.amount),
                              style: TextStyle(
                                color: context.folioSuccess,
                                fontWeight: FontWeight.w700,
                              ).tabular,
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
              const SizedBox(height: FolioSpacing.sm),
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
            style: FilledButton.styleFrom(
              backgroundColor: FolioColors.roseLight,
              foregroundColor: Colors.white,
            ),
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
    this.trailingBadge,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(FolioSpacing.md),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.md),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: trailingBadge != null ? 9.5 : null,
                      ),
                ),
              ),
              if (trailingBadge != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: context.folioSurface2,
                    borderRadius: BorderRadius.circular(FolioRadius.pill),
                    border: Border.all(
                      color: context.folioBorder,
                      width: FolioBorders.hairline,
                    ),
                  ),
                  child: Text(
                    trailingBadge!,
                    style: TextStyle(
                      color: context.folioTextSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: FolioSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: valueColor ?? context.folioTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ).tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _CyclePaymentRow extends StatelessWidget {
  const _CyclePaymentRow({
    required this.entry,
    required this.onRevert,
  });

  final PaymentHistoryEntry entry;
  final VoidCallback onRevert;

  @override
  Widget build(BuildContext context) {
    final isSms = entry.sourceSmsKey != null ||
        entry.note.toUpperCase().contains('SMS');
    final isImap = entry.note.toUpperCase().contains('IMAP');
    final badgeLabel = isImap ? 'IMAP' : (isSms ? 'SMS' : 'Manual');
    final badgeColor = isSms || isImap
        ? context.folioAccent
        : context.folioTextSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
      padding: const EdgeInsets.fromLTRB(
        FolioSpacing.md,
        FolioSpacing.xs + 2,
        FolioSpacing.xs,
        FolioSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.md),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      DueDateUtils.formatShort(entry.paidAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.folioTextSecondary,
                            fontWeight: FontWeight.w600,
                          ).tabular,
                    ),
                    const SizedBox(width: FolioSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyFormatter.formatInr(entry.amount),
                  style: TextStyle(
                    color: context.folioSuccess,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ).tabular,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Revert payment',
            onPressed: onRevert,
            icon: Icon(
              LucideIcons.undo2,
              size: 17,
              color: context.folioError,
            ),
          ),
        ],
      ),
    );
  }
}
