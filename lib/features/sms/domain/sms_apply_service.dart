import '../../../data/db/app_database.dart';
import '../../../data/repositories/folio_repository.dart';
import '../../banks/domain/bank_balance_engine.dart';
import '../../cards/domain/billing_cycle_utils.dart';
import '../../statements/parser/statement_models.dart';
import '../../statements/parser/transaction_categorizer.dart';
import '../parser/sms_models.dart';
import 'sms_payment_guard.dart';

class SmsBatchApplyResult {
  const SmsBatchApplyResult({
    required this.bankApplied,
    required this.cardApplied,
    required this.skippedCount,
  });

  final int bankApplied;
  final int cardApplied;
  final int skippedCount;

  int get totalApplied => bankApplied + cardApplied;

  String toToastMessage() {
    if (totalApplied == 0) {
      return 'No new bank or card updates needed.';
    }
    final parts = <String>[];
    if (bankApplied > 0) parts.add('$bankApplied bank');
    if (cardApplied > 0) parts.add('$cardApplied card');
    final suffix = totalApplied == 1 ? 'update' : 'updates';
    return 'Synced ${parts.join(' & ')} $suffix';
  }
}

/// Shared execution service applying parsed SMS/IMAP updates chronologically
/// through [BankBalanceEngine] and [BillingCycleUtils] priority guards.
///
/// Used identically by both the manual [SmsReviewSheet] and opt-in Auto-Apply.
abstract final class SmsApplyService {
  static Future<SmsBatchApplyResult> applyUpdates({
    required FolioRepository repo,
    required List<SmsParsedUpdate> updates,
    required List<CreditCardEntry> cards,
    required List<BankAccountEntry> banks,
    required bool remindersEnabled,
  }) async {
    if (updates.isEmpty) {
      return const SmsBatchApplyResult(
        bankApplied: 0,
        cardApplied: 0,
        skippedCount: 0,
      );
    }

    // Always process oldest -> newest so snapshots and deltas stay accurate.
    final sorted = List<SmsParsedUpdate>.from(updates)
      ..sort((a, b) {
        final cmp = a.smsDateMs.compareTo(b.smsDateMs);
        return cmp != 0 ? cmp : a.smsId.compareTo(b.smsId);
      });

    var bankApplied = 0;
    var cardApplied = 0;
    var skipped = 0;

    final insertedBankTxs = <({
      int id,
      int accountId,
      String direction,
      double amount,
      DateTime txDate,
    })>[];
    final cardPaymentEvents = <({double amount, DateTime txDate})>[];

    // Keep live mutable snapshots of cards/banks inside this batch loop so
    // sequential alerts for the same account see previous updates immediately.
    final cardMap = {for (final c in cards) c.id: c};
    final bankMap = {for (final b in banks) b.id: b};

    for (final u in sorted) {
      switch (u.type) {
        case SmsUpdateType.bankDebit:
        case SmsUpdateType.bankCredit:
        case SmsUpdateType.bankBalance:
          final bank = BankBalanceEngine.matchBankAccount(
            bankMap.values.toList(),
            bankName: u.bankName,
            tailDigits: u.matchTail,
          );
          if (bank == null) {
            skipped++;
            continue;
          }
          final txDate =
              u.txDate ?? DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          final direction = u.isCredit ? 'credit' : 'debit';
          final hasTxAmount = u.availableBalance == null
              ? u.amount > 0
              : (u.amount > 0 && (u.amount - u.availableBalance!).abs() > 0.001);
          final outcome = await repo.applyBankSmsUpdate(
            accountId: bank.id,
            txDate: txDate,
            amount: hasTxAmount ? u.amount : 0.0,
            direction: direction,
            counterparty: (u.counterparty ?? '').trim(),
            paymentMode: u.paymentMode ?? 'OTHER',
            referenceId: u.referenceId,
            balanceAfter: u.availableBalance,
            source: u.source,
            hasTxAmount: hasTxAmount,
          );
          if (outcome.insertedId != null && hasTxAmount) {
            insertedBankTxs.add((
              id: outcome.insertedId!,
              accountId: bank.id,
              direction: direction,
              amount: u.amount,
              txDate: txDate,
            ));
          }
          if (outcome.account != null) {
            bankMap[bank.id] = outcome.account!;
          }
          if (outcome.outcome == BankApplyOutcome.appliedSnapshot ||
              outcome.outcome == BankApplyOutcome.appliedDelta) {
            bankApplied++;
          } else {
            skipped++;
          }

        case SmsUpdateType.cardBillDue:
          final card = BankBalanceEngine.matchCreditCard(
            cardMap.values.toList(),
            bankName: u.bankName,
            last4: u.last4,
            requireExactLast4: true,
          );
          if (card == null) {
            skipped++;
            continue;
          }
          final smsTime = DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          final updated = await repo.updateCardBillDueFromSms(
            cardId: card.id,
            totalDue: u.amount,
            minDue: u.minDue,
            dueDay: u.dueDay,
            dueDate: u.dueDate,
            smsTimestamp: smsTime,
            remindersEnabled: remindersEnabled,
          );
          if (u.availableLimit != null) {
            await repo.updateCardAvailableLimit(
              cardId: card.id,
              availableLimit: u.availableLimit!,
              updatedAt: smsTime,
            );
          }
          final refreshed = await repo.getCardById(card.id);
          if (refreshed != null) cardMap[card.id] = refreshed;
          if (updated || u.availableLimit != null) {
            cardApplied++;
          } else {
            skipped++;
          }

        case SmsUpdateType.paymentConfirmation:
          final processedStatuses = await repo.getProcessedSmsKeyStatuses();
          final dedupeKey = await SmsPaymentGuard.dedupeKeyForUpdate(u);
          final eval = SmsPaymentGuard.evaluatePayment(
            update: u,
            dedupeKey: dedupeKey,
            cards: cardMap.values.toList(),
            processedStatuses: processedStatuses,
          );
          if (!eval.allowed || eval.card == null) {
            skipped++;
            continue;
          }
          final card = eval.card!;
          final smsTime = DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          final txDate = u.txDate ?? smsTime;
          final recorded = await repo.recordCardPaymentFromSms(
            card: card,
            amount: u.amount,
            paidAt: txDate,
            smsTimestamp: smsTime,
            referenceId: u.referenceId,
            sourceSmsKey: dedupeKey,
            remindersEnabled: remindersEnabled,
            source: u.source,
          );
          if (recorded) {
            cardPaymentEvents.add((amount: u.amount, txDate: txDate));
            final refreshed = await repo.getCardById(card.id);
            if (refreshed != null) cardMap[card.id] = refreshed;
            cardApplied++;
          } else {
            skipped++;
          }

        case SmsUpdateType.cardSpend:
          final card = BankBalanceEngine.matchCreditCard(
            cardMap.values.toList(),
            bankName: u.bankName,
            last4: u.last4,
            requireExactLast4: true,
          );
          if (card == null) {
            skipped++;
            continue;
          }
          final txDate =
              u.txDate ?? DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          final smsTime = DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          final isUnbilled = BillingCycleUtils.isUnbilledSpendDate(
            card,
            txDate,
            now: smsTime,
          );
          if (isUnbilled) {
            final merchant = u.merchant ?? '${u.bankName} Card Spend';
            final cat = TransactionCategorizer.categorize(
              ParsedTransaction(
                date: txDate,
                merchant: merchant,
                amount: u.amount,
                isCredit: u.isCredit,
                rawLine: merchant,
              ),
            );
            final inserted = await repo.logCardTransactionFromSmsIfNew(
              cardId: card.id,
              txDate: BillingCycleUtils.dayOnly(txDate),
              merchant: merchant,
              amount: u.amount,
              isCredit: u.isCredit,
              category: cat,
              source: u.source,
              eventKey: await SmsPaymentGuard.dedupeKeyForUpdate(u),
              updatedAvailableLimit: u.availableLimit,
              limitTimestamp: smsTime,
            );
            if (inserted) {
              cardApplied++;
            } else {
              skipped++;
            }
          } else if (u.availableLimit != null) {
            await repo.updateCardAvailableLimit(
              cardId: card.id,
              availableLimit: u.availableLimit!,
              updatedAt: smsTime,
            );
            cardApplied++;
          } else {
            skipped++;
          }
          final refreshed = await repo.getCardById(card.id);
          if (refreshed != null) cardMap[card.id] = refreshed;

        case SmsUpdateType.loanEmiDue:
          skipped++;
      }
    }

    // Link self-transfers across saved banks & CC bill settlements within 10 minutes.
    if (insertedBankTxs.isNotEmpty) {
      await _linkTransfersAndCcSettlements(
        repo: repo,
        insertedBankTxs: insertedBankTxs,
        cardPaymentEvents: cardPaymentEvents,
      );
    }

    return SmsBatchApplyResult(
      bankApplied: bankApplied,
      cardApplied: cardApplied,
      skippedCount: skipped,
    );
  }

  static Future<void> _linkTransfersAndCcSettlements({
    required FolioRepository repo,
    required List<({
      int id,
      int accountId,
      String direction,
      double amount,
      DateTime txDate,
    })> insertedBankTxs,
    required List<({double amount, DateTime txDate})> cardPaymentEvents,
  }) async {
    const windowMs = 10 * 60 * 1000;
    final tagged = <int, String>{};

    // Bank-to-bank self transfer check
    for (var i = 0; i < insertedBankTxs.length; i++) {
      final a = insertedBankTxs[i];
      if (a.direction != 'debit') continue;
      for (var j = 0; j < insertedBankTxs.length; j++) {
        final b = insertedBankTxs[j];
        if (b.direction != 'credit' || b.accountId == a.accountId) continue;
        if ((a.amount - b.amount).abs() < 0.01 &&
            (a.txDate.millisecondsSinceEpoch - b.txDate.millisecondsSinceEpoch)
                    .abs() <=
                windowMs) {
          tagged[a.id] = 'Transfer';
          tagged[b.id] = 'Transfer';
        }
      }
    }

    // CC Bill Settlement check against card payment confirmations in batch
    // or recent card payment history entries.
    final recentCardPayments = List<({double amount, DateTime txDate})>.from(
      cardPaymentEvents,
    );
    final persisted = await repo.getCardPaymentEvents();
    recentCardPayments.addAll(persisted);

    for (final tx in insertedBankTxs) {
      if (tx.direction != 'debit' || tagged.containsKey(tx.id)) continue;
      final matched = recentCardPayments.any(
        (p) =>
            (p.amount - tx.amount).abs() < 0.01 &&
            (p.txDate.millisecondsSinceEpoch - tx.txDate.millisecondsSinceEpoch)
                    .abs() <=
                windowMs,
      );
      if (matched) {
        tagged[tx.id] = 'CC Bill Settlement';
      }
    }

    for (final entry in tagged.entries) {
      await repo.tagBankTransactionTransfer(entry.key, entry.value);
    }
  }
}
