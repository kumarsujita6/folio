import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../../core/utils/money.dart';
import '../../core/ui/folio_toast.dart';

Future<void> confirmEmi(
  BuildContext context,
  WidgetRef ref,
  LoanEntry loan,
  bool reminders,
) async {
  bool? deduct = false;
  if (!loan.isPaidThisMonth && loan.linkedBankAccountId != null) {
    deduct = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record EMI'),
        content: Text(
          'Deduct \u20B9${Money.edit(loan.emiAmount)} from the linked bank? Choose Record only if the debit already appears in your balance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Record only'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Record & deduct'),
          ),
        ],
      ),
    );
  }
  if (!context.mounted || deduct == null) return;
  await ref
      .read(folioRepositoryProvider)
      .toggleLoanPaid(
        loan,
        markPaid: !loan.isPaidThisMonth,
        deduct: deduct,
        remindersEnabled: reminders,
      );
  if (context.mounted) {
    FolioToast.success(
      context,
      loan.isPaidThisMonth ? 'EMI reverted' : 'EMI recorded',
    );
  }
}
