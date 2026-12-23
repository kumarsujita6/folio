import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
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
        child: loansAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (loans) {
            return ListView(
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
                      'Loans & EMIs',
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
                          LoanFormSheet.show(context);
                        },
                        icon: const Icon(LucideIcons.plus, size: 20),
                        tooltip: 'Add Loan',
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
                        'REMAINING EMIS THIS MONTH',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: FolioSpacing.xs),
                      OdometerAmount(
                        amount: summary.remainingLoanDue,
                        style: Theme.of(context).textTheme.displaySmall ??
                            const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: FolioSpacing.xs),
                      Text(
                        'Total monthly commitment: ${CurrencyFormatter.formatInr(summary.totalLoanDue)} across ${loans.length} loan${loans.length == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodySmall?.tabular,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: FolioSpacing.lg),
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
                          'Track home, auto, personal, or education EMIs with payoff bars and linked bank balance warnings.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: FolioSpacing.md),
                        FolioPressScale(
                          child: FilledButton.icon(
                            onPressed: () => LoanFormSheet.show(context),
                            icon: const Icon(LucideIcons.plus, size: 18),
                            label: const Text('Add Loan / EMI'),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final loan in loans)
                    LoanCardTile(
                      loan: loan,
                      linkedBank: loan.linkedBankAccountId == null
                          ? null
                          : banks.cast<BankAccountEntry?>().firstWhere(
                                (b) => b?.id == loan.linkedBankAccountId,
                                orElse: () => null,
                              ),
                      onTogglePaid: () {
                        ref.read(folioRepositoryProvider).toggleLoanPaid(
                              loan,
                              markPaid: !loan.isPaidThisMonth,
                              remindersEnabled: remindersEnabled,
                            );
                      },
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LoanDetailScreen(loanId: loan.id),
                          ),
                        );
                      },
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
