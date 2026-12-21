import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/skins/card_skin.dart';
import '../../cards/skins/procedural_card_painter.dart';
import '../widgets/loan_form_sheet.dart';

class LoanDetailScreen extends ConsumerWidget {
  const LoanDetailScreen({super.key, required this.loanId});

  final int loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(loansProvider).value ?? const [];
    final banks = ref.watch(bankAccountsProvider).value ?? const [];
    final loan = loans.cast<LoanEntry?>().firstWhere(
          (l) => l?.id == loanId,
          orElse: () => null,
        );
    final remindersEnabled = ref.watch(appSettingsProvider).remindersEnabled;

    if (loan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Loan not found')),
      );
    }

    final linkedBank = loan.linkedBankAccountId == null
        ? null
        : banks.cast<BankAccountEntry?>().firstWhere(
              (b) => b?.id == loan.linkedBankAccountId,
              orElse: () => null,
            );
    final historyAsync = ref.watch(
      paymentHistoryProvider((entityType: 'loan', entityId: loan.id)),
    );
    final skin = CardSkins.byId(loan.skinId);
    final progress = loan.totalEmis > 0
        ? (loan.paidEmis / loan.totalEmis).clamp(0.0, 1.0)
        : 0.0;
    final remainingEmis = (loan.totalEmis - loan.paidEmis).clamp(0, loan.totalEmis);

    return Scaffold(
      appBar: AppBar(
        title: Text(loan.loanName),
        actions: [
          IconButton(
            onPressed: () => LoanFormSheet.show(context, existing: loan),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Loan?'),
                  content: Text(
                    'Delete ${loan.loanName} and its EMI history from Folio?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: FolioColors.crimson,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                await ref.read(folioRepositoryProvider).deleteLoan(loan.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        physics: const BouncingScrollPhysics(),
        children: [
          Hero(
            tag: 'loan_card_${loan.id}',
            child: Material(
              type: MaterialType.transparency,
              child: CustomPaint(
                painter: ProceduralCardPainter(skin: skin, cornerRadius: 22),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${loan.lenderName.toUpperCase()} \u00B7 ${loan.loanType.toUpperCase()}',
                        style: TextStyle(
                          color: skin.subtleTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.formatInr(loan.emiAmount),
                        style: TextStyle(
                          color: skin.textColor,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: Colors.black.withValues(alpha: 0.3),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(skin.accentColor),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${loan.paidEmis} paid \u00B7 $remainingEmis remaining of ${loan.totalEmis} EMIs',
                        style: TextStyle(
                          color: skin.subtleTextColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.folioSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.folioBorder),
            ),
            child: Column(
              children: [
                _InfoRow(
                  label: 'Next Debit Date',
                  value: DueDateUtils.formatFull(
                    DueDateUtils.nextDueDate(loan.emiDay),
                  ),
                ),
                const Divider(height: 20),
                _InfoRow(
                  label: 'Est. Remaining Outflow',
                  value: CurrencyFormatter.formatInr(
                    remainingEmis * loan.emiAmount,
                  ),
                ),
                if (linkedBank != null) ...[
                  const Divider(height: 20),
                  _InfoRow(
                    label: 'Auto-Debit Account',
                    value:
                        '${linkedBank.bankName} \u2022\u2022 ${linkedBank.last4} (${CurrencyFormatter.formatInr(linkedBank.currentBalance)})',
                    valueColor: linkedBank.currentBalance < loan.emiAmount
                        ? FolioColors.crimson
                        : FolioColors.emerald,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: remainingEmis == 0 && !loan.isPaidThisMonth
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    ref.read(folioRepositoryProvider).toggleLoanPaid(
                          loan,
                          markPaid: !loan.isPaidThisMonth,
                          remindersEnabled: remindersEnabled,
                        );
                  },
            style: FilledButton.styleFrom(
              backgroundColor: loan.isPaidThisMonth
                  ? context.folioElevated
                  : FolioColors.emerald,
              foregroundColor: loan.isPaidThisMonth
                  ? context.folioTextPrimary
                  : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(
              loan.isPaidThisMonth
                  ? Icons.undo_rounded
                  : Icons.check_circle_rounded,
            ),
            label: Text(
              loan.isPaidThisMonth
                  ? 'Undo This Month\'s EMI'
                  : 'Mark EMI Paid This Month',
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'EMI HISTORY',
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
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Text(
                    'No EMI payments recorded yet.',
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
                            const Icon(
                              Icons.check_circle_rounded,
                              color: FolioColors.emerald,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.note.isEmpty
                                        ? 'EMI paid'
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
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor ?? context.folioTextPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
