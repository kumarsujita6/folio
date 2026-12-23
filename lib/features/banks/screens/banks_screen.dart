import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/widgets/cash_flow_pill.dart';
import '../../cards/widgets/odometer_amount.dart';
import '../widgets/bank_card_tile.dart';
import '../widgets/bank_form_sheet.dart';
import 'bank_detail_screen.dart';

class BanksScreen extends ConsumerWidget {
  const BanksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banksAsync = ref.watch(bankAccountsProvider);
    final summary = ref.watch(cashFlowSummaryProvider);

    return Scaffold(
      body: SafeArea(
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (banks) => ListView(
            padding: const EdgeInsets.fromLTRB(
              FolioSpacing.lg,
              FolioSpacing.sm,
              FolioSpacing.lg,
              FolioSpacing.xl,
            ),
            physics: const BouncingScrollPhysics(),
            children: [
              Row(
                children: [
                  Text(
                    'Bank Accounts',
                    style: TextStyle(
                      color: context.folioTextPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: FolioTypography.trackingPx(24, -0.025),
                    ),
                  ),
                  const Spacer(),
                  FolioPressScale(
                    child: IconButton.filledTonal(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        BankFormSheet.show(context);
                      },
                      icon: const Icon(LucideIcons.plus, size: 20),
                      tooltip: 'Add Bank Account',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FolioSpacing.md),
              Container(
                padding: const EdgeInsets.all(FolioSpacing.lg),
                decoration: BoxDecoration(
                  color: context.folioSurface1,
                  borderRadius: BorderRadius.circular(FolioRadius.card),
                  border: Border.all(
                    color: context.folioBorder,
                    width: FolioBorders.hairline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL LIQUID BALANCE',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: FolioSpacing.xs),
                    OdometerAmount(
                      amount: summary.totalBankBalance,
                      style: Theme.of(context).textTheme.displaySmall ??
                          const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: FolioSpacing.sm),
                    CashFlowPill(summary: summary),
                  ],
                ),
              ),
              const SizedBox(height: FolioSpacing.lg),
              if (banks.isEmpty)
                Container(
                  padding: const EdgeInsets.all(FolioSpacing.xl),
                  decoration: BoxDecoration(
                    color: context.folioSurface1,
                    borderRadius: BorderRadius.circular(FolioRadius.card),
                    border: Border.all(
                      color: context.folioBorder,
                      width: FolioBorders.hairline,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: context.folioSurface2,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.folioBorder,
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Icon(
                          LucideIcons.landmark,
                          size: 24,
                          color: context.folioTextMuted,
                        ),
                      ),
                      const SizedBox(height: FolioSpacing.sm),
                      Text(
                        'No bank accounts added',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: FolioSpacing.xxs),
                      Text(
                        'Add savings, salary, or current balances manually to power the Cash-Flow Check against upcoming dues.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: FolioSpacing.md),
                      FolioPressScale(
                        child: FilledButton.icon(
                          onPressed: () => BankFormSheet.show(context),
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: const Text('Add Bank Account'),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final account in banks)
                  BankCardTile(
                    account: account,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BankDetailScreen(accountId: account.id),
                        ),
                      );
                    },
                    onQuickUpdateBalance: () =>
                        _showQuickBalanceDialog(context, ref, account),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showQuickBalanceDialog(
    BuildContext context,
    WidgetRef ref,
    BankAccountEntry account,
  ) async {
    final ctrl = TextEditingController(
      text: account.currentBalance.toStringAsFixed(0),
    );
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update ${account.bankName}'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Current Balance (\u20B9)',
              prefixText: '\u20B9 ',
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
      await ref.read(folioRepositoryProvider).updateBankBalance(
            account.id,
            FolioValidators.parseAmount(ctrl.text),
          );
    }
    ctrl.dispose();
  }
}
