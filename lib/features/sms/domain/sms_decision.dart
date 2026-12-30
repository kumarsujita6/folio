import '../../../data/db/app_database.dart';
import '../../banks/domain/bank_balance_engine.dart';
import '../../cards/domain/billing_cycle_utils.dart';
import '../parser/sms_models.dart';
import 'sms_payment_guard.dart';

/// Shared evaluation result consumed identically by Diagnostics, Scanner, and
/// the Review sheet so reasons, confidence, and next steps never diverge.
class SmsVaultDecision {
  const SmsVaultDecision({
    required this.status,
    required this.outcomeCode,
    required this.reason,
    required this.confidenceLabel,
    required this.nextStep,
    this.matchedTarget,
    this.blocked = false,
  });

  final SmsDiagnosticStatus status;
  final String outcomeCode;
  final String reason;
  final String confidenceLabel;
  final String nextStep;
  final String? matchedTarget;
  final bool blocked;
}

abstract final class SmsDecisionEvaluator {
  static SmsVaultDecision evaluate({
    required SmsParseDiagnostic diag,
    required List<BankAccountEntry> banks,
    required List<CreditCardEntry> cards,
    required Map<String, String> processedStatuses,
    String? dedupeKey,
  }) {
    final u = diag.update;
    if (u == null) {
      final isIgnored = diag.status == SmsDiagnosticStatus.ignored;
      return SmsVaultDecision(
        status: diag.status,
        outcomeCode: isIgnored ? 'ignored_non_posting' : 'unmatched_review',
        reason: diag.reason ?? 'Non-Financial',
        confidenceLabel: isIgnored ? 'Excluded' : 'Needs checking',
        nextStep: isIgnored
            ? 'No action needed.'
            : 'Check the original message in Discover or add it manually.',
      );
    }

    switch (u.type) {
      case SmsUpdateType.bankDebit:
      case SmsUpdateType.bankCredit:
      case SmsUpdateType.bankBalance:
        final bank = BankBalanceEngine.matchBankAccount(
          banks,
          bankName: u.bankName,
          tailDigits: u.matchTail,
        );
        if (bank == null) {
          return const SmsVaultDecision(
            status: SmsDiagnosticStatus.unmatched,
            outcomeCode: 'bank_unmatched',
            reason: 'Account tail not found',
            confidenceLabel: 'Unlinked',
            nextStep: 'Link or add this bank account in Money.',
            blocked: true,
          );
        }
        final target = '${bank.bankName} \u2022\u2022 ${bank.last4}';
        final txTime =
            u.txDate ?? DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
        if (u.availableBalance == null &&
            !txTime.isAfter(bank.balanceUpdatedAt)) {
          return SmsVaultDecision(
            status: SmsDiagnosticStatus.unmatched,
            outcomeCode: 'bank_older_than_baseline',
            reason: 'Older than balanceUpdatedAt',
            confidenceLabel: 'Historical',
            nextStep:
                'Recorded for history only; will not rewind a newer balance.',
            matchedTarget: target,
            blocked: true,
          );
        }
        return SmsVaultDecision(
          status: SmsDiagnosticStatus.matched,
          outcomeCode: 'bank_matched',
          reason: u.displayTypeLabel,
          confidenceLabel:
              u.availableBalance != null ? 'Verified balance' : 'Matched debit',
          nextStep: 'Ready to apply to $target.',
          matchedTarget: target,
        );

      case SmsUpdateType.paymentConfirmation:
        final eval = SmsPaymentGuard.evaluatePayment(
          update: u,
          dedupeKey: dedupeKey ?? '',
          cards: cards,
          processedStatuses: processedStatuses,
        );
        final matchedTarget = eval.card != null
            ? '${eval.card!.bankName} \u2022\u2022 ${eval.card!.last4}'
            : null;
        if (!eval.allowed) {
          final isMissingTail =
              eval.skipReason == SmsSkipReasons.missingExactCardLast4;
          return SmsVaultDecision(
            status: isMissingTail
                ? SmsDiagnosticStatus.unmatched
                : SmsDiagnosticStatus.ignored,
            outcomeCode: isMissingTail
                ? 'payment_missing_last4'
                : 'payment_blocked',
            reason: eval.skipReason ?? SmsSkipReasons.accountTailNotFound,
            confidenceLabel: 'Blocked',
            nextStep: isMissingTail
                ? 'Choose the exact card manually before confirming.'
                : 'Review payment history before making any change.',
            matchedTarget: matchedTarget,
            blocked: true,
          );
        }
        return SmsVaultDecision(
          status: SmsDiagnosticStatus.matched,
          outcomeCode: u.strongReference
              ? 'payment_strong_ref'
              : 'payment_review',
          reason: u.displayTypeLabel,
          confidenceLabel:
              u.strongReference ? 'Strong reference' : 'Needs confirmation',
          nextStep: u.strongReference
              ? 'Verify against your bank debit before applying.'
              : 'Reference is weak or absent; confirm manually.',
          matchedTarget: matchedTarget,
        );

      case SmsUpdateType.cardBillDue:
      case SmsUpdateType.cardSpend:
        final card = BankBalanceEngine.matchCreditCard(
          cards,
          bankName: u.bankName,
          last4: u.last4,
          requireExactLast4: u.type == SmsUpdateType.cardBillDue,
        );
        if (card == null) {
          return const SmsVaultDecision(
            status: SmsDiagnosticStatus.unmatched,
            outcomeCode: 'card_unmatched',
            reason: SmsSkipReasons.accountTailNotFound,
            confidenceLabel: 'Unlinked',
            nextStep: 'Choose or add the matching credit card in Wallet.',
            blocked: true,
          );
        }
        final target = '${card.bankName} \u2022\u2022 ${card.last4}';
        if (u.type == SmsUpdateType.cardBillDue) {
          if (u.dueDate == null) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.unmatched,
              outcomeCode: 'bill_missing_due_date',
              reason: 'Due date missing or ambiguous',
              confidenceLabel: 'Incomplete',
              nextStep: 'Set the due date inline before applying.',
              matchedTarget: target,
              blocked: true,
            );
          }
          final smsDate = DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          if (card.manualBillAnchorAt != null &&
              !smsDate.isAfter(card.manualBillAnchorAt!)) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.ignored,
              outcomeCode: 'bill_before_manual_edit',
              reason: SmsSkipReasons.beforeManualEdit,
              confidenceLabel: 'Protected',
              nextStep: 'Your manual edit is newer than this alert.',
              matchedTarget: target,
              blocked: true,
            );
          }
          final inferredStmt = u.statementDate ??
              BillingCycleUtils.inferStatementDateFromDueDate(
                dueDate: u.dueDate!,
                statementDay: card.statementDay,
                dueDay: u.dueDay ?? card.dueDay,
              );
          final decision = BillingCycleUtils.evaluateBillUpdate(
            currentActiveStatementDate: card.activeStatementDate,
            currentBillSource: card.billSource,
            currentIsPaid: card.isPaidThisCycle,
            newStatementDate: inferredStmt,
            incomingSource: 'sms',
          );
          if (decision == BillUpdateDecision.blockedOlderCycle) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.ignored,
              outcomeCode: 'bill_older_cycle',
              reason: SmsSkipReasons.beforeStatementDate,
              confidenceLabel: 'Older cycle',
              nextStep: 'Kept for reference; newer statement stays active.',
              matchedTarget: target,
              blocked: true,
            );
          }
          if (decision == BillUpdateDecision.blockedAlreadyPaid) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.ignored,
              outcomeCode: 'bill_cycle_paid',
              reason: SmsSkipReasons.cycleAlreadyPaid,
              confidenceLabel: 'Already paid',
              nextStep: 'No change needed for this paid cycle.',
              matchedTarget: target,
              blocked: true,
            );
          }
          if (decision == BillUpdateDecision.blockedLowerPriority) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.unmatched,
              outcomeCode: 'bill_lower_priority',
              reason:
                  'Blocked by higher-priority ${card.billSource.toUpperCase()}',
              confidenceLabel: 'Protected',
              nextStep: 'PDF statement takes priority over SMS reminders.',
              matchedTarget: target,
              blocked: true,
            );
          }
          if (decision == BillUpdateDecision.openNewCycle &&
              card.totalDue > card.paidAmount &&
              !card.isPaidThisCycle &&
              card.activeStatementDate != null &&
              inferredStmt.isAfter(card.activeStatementDate!)) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.unmatched,
              outcomeCode: 'bill_carry_forward_review',
              reason: 'Earlier cycle still unpaid \u2014 reconcile carry forward',
              confidenceLabel: 'Needs reconciliation',
              nextStep:
                  'Open the card in Wallet to confirm whether this statement includes the prior unpaid balance.',
              matchedTarget: target,
              blocked: true,
            );
          }
          if (u.autoDebitScheduled) {
            return SmsVaultDecision(
              status: SmsDiagnosticStatus.matched,
              outcomeCode: 'bill_with_auto_debit',
              reason: 'CC Bill (auto-debit scheduled)',
              confidenceLabel: 'Check statement',
              nextStep:
                  'Confirm the bill only. Scheduled auto-debit never posts a bank debit.',
              matchedTarget: target,
            );
          }
        }
        return SmsVaultDecision(
          status: SmsDiagnosticStatus.matched,
          outcomeCode: u.type == SmsUpdateType.cardBillDue
              ? 'bill_matched'
              : 'spend_matched',
          reason: u.displayTypeLabel,
          confidenceLabel: 'Matched card',
          nextStep: 'Verify amount and date before applying.',
          matchedTarget: target,
        );

      case SmsUpdateType.loanEmiDue:
        return SmsVaultDecision(
          status: SmsDiagnosticStatus.matched,
          outcomeCode: 'emi_evidence',
          reason: u.displayTypeLabel,
          confidenceLabel:
              u.strongReference ? 'Strong reference' : 'Needs confirmation',
          nextStep:
              'Link to the matching bank EMI debit in Discover or Money.',
          matchedTarget: u.bankName,
        );
    }
  }
}
