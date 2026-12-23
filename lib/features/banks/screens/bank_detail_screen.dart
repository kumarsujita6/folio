import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
                        '${account.bankName.toUpperCase()} \u00B7 ${account.accountType.toUpperCase()}',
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
                        'Account \u2022\u2022 ${account.last4} \u00B7 Updated ${DueDateUtils.formatFull(account.updatedAt)}',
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
                      color: account.currentBalance < loan.emiAmount &&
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
                            style:
                                Theme.of(context).textTheme.bodySmall?.tabular,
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
}
