import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/folio_repository.dart';

Future<void> chooseUndo(
  BuildContext context,
  FolioRepository repo,
  CreditCardEntry card,
  bool reminders,
) async {
  final payments = await repo
      .watchPaymentHistory(entityType: 'card', entityId: card.id)
      .first;
  if (!context.mounted) return;
  final choice = await showDialog<int>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: const Text('Choose a payment'),
      children: [
        for (final p in payments.where(
          (p) => p.cycleAt == card.activeStatementDate,
        ))
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, p.id),
            child: Text(
              '\u20B9${Money.edit(p.amount)} on ${p.paidAt.toString().split(" ").first}\n${p.bankTxId == null
                  ? "No bank entry"
                  : p.ownsDebit == false
                  ? "Unlink only. Bank unchanged."
                  : "Reverse the local bank debit."}',
            ),
          ),
        const Divider(),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, 0),
          child: const Text('Reset all payments this cycle'),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        choice == 0 ? 'Reset the entire cycle?' : 'Undo this payment?',
      ),
      content: const Text(
        'Folio reverses only linked debits it created. Imported debits stay in the ledger. No money will move.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(choice == 0 ? 'Reset all' : 'Undo'),
        ),
      ],
    ),
  );
  if (confirm != true) return;
  if (choice == 0) {
    await repo.toggleCardPaid(
      card,
      markPaid: false,
      remindersEnabled: reminders,
    );
  } else {
    await repo.revertCardPayment(choice, remindersEnabled: reminders);
  }
}
