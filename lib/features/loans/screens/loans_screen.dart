import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              physics: const BouncingScrollPhysics(),
              children: [
                Row(
                  children: [
                    Text(
                      'Loans & EMIs',
                      style: TextStyle(
                        color: context.folioTextPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        LoanFormSheet.show(context);
                      },
                      icon: const Icon(Icons.add_rounded),
                      tooltip: 'Add Loan',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'REMAINING EMIS THIS MONTH',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.2,
                            ),
                      ),
                      const SizedBox(height: 6),
                      OdometerAmount(
                        amount: summary.remainingLoanDue,
                        style: Theme.of(context).textTheme.displaySmall ??
                            const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Total monthly commitment: ${CurrencyFormatter.formatInr(summary.totalLoanDue)} across ${loans.length} loan${loans.length == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (loans.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: context.folioSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: context.folioBorder),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 40,
                          color: context.folioTextMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No loans tracked yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Track home, auto, personal, or education EMIs with payoff bars and linked bank balance warnings.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => LoanFormSheet.show(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Loan / EMI'),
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
