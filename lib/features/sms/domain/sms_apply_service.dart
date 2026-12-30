import '../../../core/utils/money.dart';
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
    this.applied = const [],
  });

  final int bankApplied;
  final int cardApplied;
  final int skippedCount;
  final List<SmsParsedUpdate> applied;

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
    final applied = <SmsParsedUpdate>[];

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
          final hasTxAmount = u.hasTransaction ?? (u.availableBalance == null
              ? u.amount > 0
              : (u.amount > 0 &&
                    (u.amount - u.availableBalance!).abs() > 0.001));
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
          if (outcome.account != null) {
            bankMap[bank.id] = outcome.account!;
          }
          if (outcome.insertedId != null || outcome.outcome == BankApplyOutcome.appliedSnapshot ||
              outcome.outcome == BankApplyOutcome.appliedDelta) {
            applied.add(u);
            bankApplied++;
          } else {
            skipped++;
          }

        case SmsUpdateType.cardBillDue:
          if (u.dueDate == null) {
            skipped++;
            continue;
          }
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
          if (card.activeDueDate != null &&
              BillingCycleUtils.dayOnly(card.activeDueDate!) ==
                  BillingCycleUtils.dayOnly(u.dueDate!) &&
              card.totalDue > 0 &&
              card.paidAmount > 0 &&
              Money.paise(card.totalDue) != Money.paise(u.amount)) {
            skipped++;
            continue;
          }
          final updated = await repo.updateCardBillDueFromSms(
            cardId: card.id,
            totalDue: u.amount,
            minDue: u.minDue,
            dueDay: u.dueDay,
            dueDate: u.dueDate,
            statementDate: u.statementDate,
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
          if (updated) {
            applied.add(u);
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
            final refreshed = await repo.getCardById(card.id);
            if (refreshed != null) cardMap[card.id] = refreshed;
            applied.add(u);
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
              applied.add(u);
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
            applied.add(u);
            cardApplied++;
          } else {
            skipped++;
          }
          final refreshed = await repo.getCardById(card.id);
          if (refreshed != null) cardMap[card.id] = refreshed;

        case SmsUpdateType.loanEmiDue:
          final posted = await repo.confirmEmiAlert(
            lender: u.bankName,
            tail: u.matchTail,
            amount: u.amount,
            at: u.txDate ?? DateTime.fromMillisecondsSinceEpoch(u.smsDateMs),
            reminders: remindersEnabled,
          );
          if (posted) {
            applied.add(u);
            bankApplied++;
          } else {
            skipped++;
          }
      }
    }

    return SmsBatchApplyResult(
      bankApplied: bankApplied,
      cardApplied: cardApplied,
      skippedCount: skipped,
      applied: applied,
    );
  }
}
