import 'package:folio/core/motion/folio_transitions.dart';
import '../../../core/utils/money.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_floating_dock.dart';
import '../../../core/ui/folio_glass.dart';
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
        bottom: false,
        child: banksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (banks) => ListView(
            padding: EdgeInsets.fromLTRB(
              FolioSpacing.lg,
              FolioSpacing.xs + 2,
              FolioSpacing.lg,
              FolioFloatingDock.scrollBottomPadding(context),
            ),
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: [
              Row(
                children: [
                  Text(
                    'Banks',
                    style: TextStyle(
                      color: context.folioTextPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const Spacer(),
                  FolioGlassIconButton(
                    icon: LucideIcons.plus,
                    iconSize: 19,
                    tooltip: 'Add Bank Account',
                    onPressed: () => BankFormSheet.show(context),
                  ),
                ],
              ),
              const SizedBox(height: FolioSpacing.md),

              // Airy editorial liquid balance header matching Home
              Text(
                'TOTAL LIQUID BALANCE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: context.folioTextMuted,
                    ),
              ),
              const SizedBox(height: 4),
              OdometerAmount(
                amount: summary.totalBankBalance,
                style: TextStyle(
                  fontFamily: FolioTypography.fontFamily,
                  color: context.folioTextPrimary,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.4,
                  height: 1.06,
                ),
              ),
              const SizedBox(height: FolioSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: CashFlowPill(summary: summary),
              ),
              const SizedBox(height: FolioSpacing.lg + 2),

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
                    boxShadow: context.folioCardShadow,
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
                        'Add savings, salary, or current balances to check cash flow against upcoming bills.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: FolioSpacing.md),
                      FolioBubbleTap(
                        child: FilledButton.icon(
                          onPressed: () => BankFormSheet.show(context),
                          icon: const Icon(LucideIcons.plus, size: 17),
                          label: const Text('Add Bank Account'),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (var i = 0; i < banks.length; i++)
                  FolioStaggerEntrance(
                    index: i,
                    child: BankCardTile(
                      account: banks[i],
                      onTap: () {
                        Navigator.of(context).push(
                          FolioSmoothRoute<void>(
                            builder: (_) =>
                                BankDetailScreen(accountId: banks[i].id),
                          ),
                        );
                      },
                      onQuickUpdateBalance: () =>
                          _showQuickBalanceDialog(context, ref, banks[i]),
                    ),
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
      text: Money.edit(account.currentBalance),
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
