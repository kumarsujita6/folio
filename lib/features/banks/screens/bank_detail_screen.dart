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

    final linkedLoans =
        loans.where((l) => l.linkedBankAccountId == account.id).toList();
    final skin = CardSkins.byId(account.skinId);

    return Scaffold(
      appBar: AppBar(
        title: Text(account.accountNickname),
        actions: [
          IconButton(
            onPressed: () => BankFormSheet.show(context, existing: account),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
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
                        backgroundColor: FolioColors.crimson,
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
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        physics: const BouncingScrollPhysics(),
        children: [
          Hero(
            tag: 'bank_card_${account.id}',
            child: Material(
              type: MaterialType.transparency,
              child: CustomPaint(
                painter: ProceduralCardPainter(skin: skin, cornerRadius: 22),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${account.bankName.toUpperCase()} \u00B7 ${account.accountType.toUpperCase()}',
                        style: TextStyle(
                          color: skin.subtleTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        CurrencyFormatter.formatInr(account.currentBalance),
                        style: TextStyle(
                          color: skin.textColor,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Account \u2022\u2022 ${account.last4} \u00B7 Updated ${DueDateUtils.formatFull(account.updatedAt)}',
                        style: TextStyle(
                          color: skin.subtleTextColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'LINKED AUTO-DEBIT EMIS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          if (linkedLoans.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.folioSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.folioBorder),
              ),
              child: Text(
                'No loan EMIs linked to this bank account.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            for (final loan in linkedLoans)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.folioSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.folioBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      account.currentBalance < loan.emiAmount &&
                              !loan.isPaidThisMonth
                          ? Icons.warning_amber_rounded
                          : Icons.event_repeat_rounded,
                      color: account.currentBalance < loan.emiAmount &&
                              !loan.isPaidThisMonth
                          ? FolioColors.crimson
                          : FolioColors.emerald,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.loanName,
                            style: TextStyle(
                              color: context.folioTextPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Debit on day ${loan.emiDay} \u00B7 ${loan.isPaidThisMonth ? "Paid this month" : "Pending"}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatInr(loan.emiAmount),
                      style: TextStyle(
                        color: context.folioTextPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
