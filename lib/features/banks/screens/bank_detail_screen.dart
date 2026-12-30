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
import '../../cards/skins/card_skin.dart';
import '../../cards/skins/procedural_card_painter.dart';
import '../domain/bank_balance_engine.dart';
import '../widgets/bank_form_sheet.dart';

class BankDetailScreen extends ConsumerWidget {
  const BankDetailScreen({super.key, required this.accountId});

  final int accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banks = ref.watch(bankAccountsProvider).value ?? const [];
    final loans = ref.watch(loansProvider).value ?? const [];
    final account = banks.cast<BankAccountEntry?>().firstWhere(
      (b) => b?.id == accountId,
      orElse: () => null,
    );

    if (account == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Account not found')),
      );
    }

    final txsAsync = ref.watch(bankTransactionsProvider(account.id));
    final linkedLoans = loans
        .where((l) => l.linkedBankAccountId == account.id)
        .toList();
    final skin = CardSkins.byId(account.skinId);
    final updatedLabel =
        'Updated ${BankBalanceEngine.relativeTime(account.balanceUpdatedAt)} \u00B7 ${BankBalanceEngine.sourceBadge(account.lastBalanceSource)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(account.accountNickname),
        actions: [
          IconButton(
            tooltip: 'Edit Account',
            onPressed: () => BankFormSheet.show(context, existing: account),
            icon: const Icon(LucideIcons.pencil, size: 19),
          ),
          IconButton(
            tooltip: 'Delete Account',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Bank Account?'),
                  content: Text(
                    'Remove ${account.bankName} \u2022\u2022 ${account.last4}? Any linked loans will simply be unlinked.',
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
                HapticFeedback.mediumImpact();
                await ref
                    .read(folioRepositoryProvider)
                    .deleteBankAccount(account.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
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
          Hero(
            tag: 'bank_card_${account.id}',
            child: Material(
              type: MaterialType.transparency,
              child: CustomPaint(
                painter: ProceduralCardPainter(
                  skin: skin,
                  cornerRadius: FolioRadius.card,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(FolioSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [account.bankName.toUpperCase(),if(account.accountType.toLowerCase()!='unknown') account.accountType.toUpperCase()].join(' \u00B7 '),
                        style: TextStyle(
                          color: skin.subtleTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: FolioTypography.trackingPx(
                            11,
                            FolioTypography.microLabelTrackingEm,
                          ),
                        ),
                      ),
                      const SizedBox(height: FolioSpacing.xs),
                      Text(
                        CurrencyFormatter.formatInr(account.currentBalance),
                        style: TextStyle(
                          color: skin.textColor,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: FolioTypography.trackingPx(
                            32,
                            FolioTypography.displayTrackingEm,
                          ),
                        ).tabular,
                      ),
                      const SizedBox(height: FolioSpacing.xs),
                      Text(
                        'Account \u2022\u2022 ${account.last4} \u00B7 $updatedLabel',
                        style: TextStyle(
                          color: skin.subtleTextColor,
                          fontSize: 12,
                        ).tabular,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: FolioSpacing.md),

          if (banks.length > 1)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(LucideIcons.arrowRightLeft, size: 16),
                label: const Text('Transfer'),
                onPressed: () async {
                  final options = banks
                      .where((b) => b.id != accountId)
                      .toList();
                  var target = options.first.id;
                  final key = GlobalKey<FormState>();
                  String amount = '';
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Transfer between accounts'),
                      content: Form(
                        key: key,
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DropdownButtonFormField<int>(
                                isExpanded: true,
                                initialValue: target,
                                decoration: const InputDecoration(
                                  labelText: 'To',
                                ),
                                items: [
                                  for (final b in options)
                                    DropdownMenuItem(
                                      value: b.id,
                                      child: Text(
                                        '${b.accountNickname} \u2022\u2022 ${b.last4}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (v) => target = v!,
                              ),
                              TextFormField(
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Amount',
                                  prefixText: '\u20B9 ',
                                ),
                                validator: (v) => FolioValidators.amount(
                                  v,
                                  label: 'amount',
                                  allowZero: false,
                                ),
                                onChanged: (v) => amount = v,
                              ),
                            ],
                          ),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () {
                            if (key.currentState!.validate()) {
                              Navigator.pop(ctx, true);
                            }
                          },
                          child: const Text('Record transfer'),
                        ),
                      ],
                    ),
                  );
                  if (ok != true || !context.mounted) return;
                  await ref
                      .read(folioRepositoryProvider)
                      .transfer(
                        accountId,
                        target,
                        FolioValidators.parseAmount(amount),
                      );
                  if (context.mounted) {
                    FolioToast.success(context, 'Transfer recorded');
                  }
                },
              ),
            ),
          // Quick actions: + Debit, + Credit, Set Exact Balance
          Row(
            children: [
              Expanded(
                child: FolioBubbleTap(
                  child: OutlinedButton.icon(
                    onPressed: () => _showManualTxDialog(
                      context,
                      ref,
                      account,
                      direction: 'debit',
                    ),
                    icon: Icon(
                      LucideIcons.minus,
                      size: 15,
                      color: context.folioError,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Expense'),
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
              const SizedBox(width: FolioSpacing.xs),
              Expanded(
                child: FolioBubbleTap(
                  child: OutlinedButton.icon(
                    onPressed: () => _showManualTxDialog(
                      context,
                      ref,
                      account,
                      direction: 'credit',
                    ),
                    icon: Icon(
                      LucideIcons.plus,
                      size: 15,
                      color: context.folioSuccess,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Income'),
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
              const SizedBox(width: FolioSpacing.xs),
              Expanded(
                flex: 2,
                child: FolioBubbleTap(
                  child: FilledButton.icon(
                    onPressed: () =>
                        _showSetExactBalanceDialog(context, ref, account),
                    icon: const Icon(LucideIcons.scale, size: 15),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Set Exact Balance'),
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
          ),

          const SizedBox(height: FolioSpacing.xl),
          Text('ACCOUNT LEDGER', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: FolioSpacing.sm),
          txsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(FolioSpacing.md),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (e, _) => Text('Error: $e'),
            data: (txs) {
              if (txs.isEmpty) {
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
                    'No debit or credit activity recorded yet. Sync SMS alerts or log a quick entry above.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }
              return _Ledger(rows: txs);
            },
          ),

          const SizedBox(height: FolioSpacing.xl),
          Text(
            'LINKED AUTO-DEBIT EMIS',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: FolioSpacing.sm),
          if (linkedLoans.isEmpty)
            Container(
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
                'No loan EMIs linked to this bank account.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            for (final loan in linkedLoans)
              Container(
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
                    Icon(
                      account.currentBalance < loan.emiAmount &&
                              !loan.isPaidThisMonth
                          ? LucideIcons.triangleAlert
                          : LucideIcons.repeat,
                      size: 19,
                      color:
                          account.currentBalance < loan.emiAmount &&
                              !loan.isPaidThisMonth
                          ? context.folioError
                          : context.folioSuccess,
                    ),
                    const SizedBox(width: FolioSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.loanName,
                            style: TextStyle(
                              color: context.folioTextPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Debit on day ${loan.emiDay} \u00B7 ${loan.isPaidThisMonth ? "Paid this month" : "Pending"}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.tabular,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatInr(loan.emiAmount),
                      style: TextStyle(
                        color: context.folioTextPrimary,
                        fontWeight: FontWeight.w700,
                      ).tabular,
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _showSetExactBalanceDialog(
    BuildContext context,
    WidgetRef ref,
    BankAccountEntry account,
  ) async {
    final ctrl = TextEditingController(
      text: account.currentBalance.toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Exact Balance'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Exact Balance (\u20B9)',
              prefixText: '\u20B9 ',
              helperText: 'Resets delta sync baseline to right now.',
            ),
            validator: (v) => FolioValidators.amount(v, label: 'balance'),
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
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      await ref
          .read(folioRepositoryProvider)
          .updateBankBalance(
            account.id,
            FolioValidators.parseAmount(ctrl.text),
          );
      if (context.mounted) {
        FolioToast.success(context, 'Balance baseline updated.');
      }
    }
    ctrl.dispose();
  }

  Future<void> _showManualTxDialog(
    BuildContext context,
    WidgetRef ref,
    BankAccountEntry account, {
    required String direction,
  }) async {
    final isCredit = direction == 'credit';
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isCredit ? 'Add Bank Credit' : 'Add Bank Debit'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountCtrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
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
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: isCredit ? 'From / Note' : 'Paid To / Note',
                  hintText: isCredit ? 'e.g. Salary, Refund' : 'e.g. UPI, Rent',
                ),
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
            child: Text(isCredit ? 'Add Credit' : 'Add Debit'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      await ref
          .read(folioRepositoryProvider)
          .recordManualBankTransaction(
            accountId: account.id,
            amount: FolioValidators.parseAmount(amountCtrl.text),
            direction: direction,
            counterparty: noteCtrl.text.trim().isEmpty
                ? (isCredit ? 'Manual Credit' : 'Manual Debit')
                : noteCtrl.text.trim(),
          );
      if (context.mounted) {
        FolioToast.success(
          context,
          isCredit ? 'Credit added to ledger.' : 'Debit deducted from ledger.',
        );
      }
    }
    amountCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _BankTransactionRow extends StatelessWidget {
  const _BankTransactionRow({required this.tx});

  final BankTransactionEntry tx;

  @override
  Widget build(BuildContext context) {
    final isCredit = tx.direction == 'credit';
    final color = isCredit ? context.folioSuccess : context.folioError;
    final title = tx.counterparty.trim().isNotEmpty
        ? tx.counterparty.trim()
        : (isCredit ? 'Incoming Credit' : 'Outgoing Debit');
    final modeText = tx.paymentMode == 'OTHER'
        ? tx.source.toUpperCase()
        : tx.paymentMode;
    final metaParts = <String>[
      DueDateUtils.formatShort(tx.txDate),
      modeText,
      if (tx.balanceAfter != null)
        'Bal ${CurrencyFormatter.formatInr(tx.balanceAfter!)}',
    ];

    return Container(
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
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? LucideIcons.arrowDownLeft : LucideIcons.arrowUpRight,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: FolioSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.folioTextPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (tx.transferTag != null &&
                        tx.transferTag!.isNotEmpty) ...[
                      const SizedBox(width: FolioSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.folioAccent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(FolioRadius.pill),
                        ),
                        child: Text(
                          tx.transferTag!,
                          style: TextStyle(
                            color: context.folioAccent,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  metaParts.join(' \u00B7 '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.tabular,
                ),
              ],
            ),
          ),
          const SizedBox(width: FolioSpacing.xs),
          Text(
            '${isCredit ? '+' : '-'}${CurrencyFormatter.formatInr(tx.amount)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ).tabular,
          ),
        ],
      ),
    );
  }
}

class _Ledger extends StatefulWidget {
  const _Ledger({required this.rows});
  final List<BankTransactionEntry> rows;
  @override
  State<_Ledger> createState() => _LedgerState();
}

class _LedgerState extends State<_Ledger> {
  String query = '';
  int count = 30;
  @override
  Widget build(BuildContext context) {
    final rows = widget.rows
        .where(
          (t) =>
              '${t.counterparty} ${t.amount} ${t.direction} ${t.paymentMode} ${t.source} ${t.txDate}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
    return Column(
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(LucideIcons.search),
            hintText: 'Search ledger or filter by debit / credit',
          ),
          onChanged: (v) => setState(() {
            query = v.toLowerCase().trim();
            count = 30;
          }),
        ),
        if (rows.isEmpty) const Text('No matching entries'),
        for (final tx in rows.take(count)) _BankTransactionRow(tx: tx),
        if (rows.length > count)
          TextButton(
            onPressed: () => setState(() => count += 30),
            child: const Text('Show earlier entries'),
          ),
      ],
    );
  }
}
