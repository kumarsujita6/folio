import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_floating_dock.dart';
import '../../../core/ui/folio_glass.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/widgets/odometer_amount.dart';
import '../widgets/loan_card_tile.dart';
import '../widgets/loan_form_sheet.dart';
import 'loan_detail_screen.dart';

class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loansAsync = ref.watch(loansProvider);
    final banks = ref.watch(bankAccountsProvider).value ?? const [];
    final summary = ref.watch(cashFlowSummaryProvider);
    final remindersEnabled = ref.watch(appSettingsProvider).remindersEnabled;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: loansAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (loans) {
            return ListView(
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
                      'Loans & EMIs',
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
                      tooltip: 'Add Loan',
                      onPressed: () => LoanFormSheet.show(context),
                    ),
                  ],
                ),
                const SizedBox(height: FolioSpacing.md),

                // Airy editorial EMI header matching Home & Banks
                Text(
                  'REMAINING EMIS THIS MONTH',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: context.folioTextMuted,
                      ),
                ),
                const SizedBox(height: 4),
                OdometerAmount(
                  amount: summary.remainingLoanDue,
                  style: TextStyle(
                    fontFamily: FolioTypography.fontFamily,
                    color: context.folioTextPrimary,
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.4,
                    height: 1.06,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Monthly total ${CurrencyFormatter.formatInr(summary.totalLoanDue)} \u00B7 ${loans.length} loan${loans.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    color: context.folioTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ).tabular,
                ),
                const SizedBox(height: FolioSpacing.lg + 2),

                if (loans.isEmpty)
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
                            LucideIcons.receiptIndianRupee,
                            size: 24,
                            color: context.folioTextMuted,
                          ),
                        ),
                        const SizedBox(height: FolioSpacing.sm),
                        Text(
                          'No loans tracked yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: FolioSpacing.xxs),
                        Text(
                          'Track home, auto, personal, or education EMIs with payoff progress and auto-debit alerts.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: FolioSpacing.md),
                        FolioBubbleTap(
                          child: FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              LoanFormSheet.show(context);
                            },
                            icon: const Icon(LucideIcons.plus, size: 17),
                            label: const Text('Add Loan / EMI'),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < loans.length; i++)
                    FolioStaggerEntrance(
                      index: i,
                      child: LoanCardTile(
                        loan: loans[i],
                        linkedBank: loans[i].linkedBankAccountId == null
                            ? null
                            : banks.cast<BankAccountEntry?>().firstWhere(
                                  (b) => b?.id == loans[i].linkedBankAccountId,
                                  orElse: () => null,
                                ),
                        onTogglePaid: () {
                          ref.read(folioRepositoryProvider).toggleLoanPaid(
                                loans[i],
                                markPaid: !loans[i].isPaidThisMonth,
                                remindersEnabled: remindersEnabled,
                              );
                        },
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LoanDetailScreen(loanId: loans[i].id),
                            ),
                          );
                        },
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
