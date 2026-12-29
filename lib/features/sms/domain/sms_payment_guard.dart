import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../../../data/db/app_database.dart';
import '../../banks/domain/bank_balance_engine.dart';
import '../../cards/domain/billing_cycle_utils.dart';
import '../parser/sms_models.dart';

/// Explicit skip/rejection reasons surfaced both in runtime guards and inside
/// the RAM-only SMS Diagnostics inspector.
abstract final class SmsSkipReasons {
  static const String beforeStatementDate = 'Before statement date';
  static const String beforeManualEdit = 'Before manual edit';
  static const String alreadyReverted = 'Already reverted';
  static const String alreadyDismissed = 'Already dismissed';
  static const String alreadyApplied = 'Already applied';
  static const String missingExactCardLast4 = 'Missing exact card last4';
  static const String accountTailNotFound = 'Account tail not found';
  static const String cycleAlreadyPaid = 'Cycle already paid';
}

class SmsPaymentGuardResult {
  const SmsPaymentGuardResult({
    required this.allowed,
    this.card,
    this.skipReason,
    required this.dedupeKey,
  });

  final bool allowed;
  final CreditCardEntry? card;
  final String? skipReason;
  final String dedupeKey;
}

/// Pure guards enforcing exact card `last4`, statement-date cutoffs, manual
/// edit/undo anchors, and deterministic SHA-256 SMS deduplication keys.
///
/// Never stores or accepts raw SMS message bodies.
abstract final class SmsPaymentGuard {
  static final Sha256 _sha256 = Sha256();

  /// Computes a deterministic SHA-256 hex key from structured metadata only.
  /// Never includes raw SMS text.
  static Future<String> buildDedupeKey({
    required SmsUpdateType type,
    required String bankName,
    String? last4,
    required double amount,
    String? referenceId,
    required int smsDateMs,
    DateTime? txDate,
  }) async {
    final normBank = bankName.trim().toLowerCase();
    final normTail = (last4 ?? '').trim();
    final normAmt = amount.abs().toStringAsFixed(2);
    final cleanRef = referenceId?.trim().toUpperCase() ?? '';
    final anchor = cleanRef.isNotEmpty
        ? 'ref:$cleanRef'
        : 'ts:${txDate != null ? BillingCycleUtils.dayOnly(txDate).millisecondsSinceEpoch : smsDateMs ~/ 60000}:${smsDateMs ~/ 60000}';
    final canonical = '${type.name}|$normBank|$normTail|$normAmt|$anchor';
    final digest = await _sha256.hash(utf8.encode(canonical));
    final buf = StringBuffer();
    for (final b in digest.bytes) {
      buf.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

  /// Convenience helper computing the deterministic key for an [SmsParsedUpdate].
  static Future<String> dedupeKeyForUpdate(SmsParsedUpdate update) {
    return buildDedupeKey(
      type: update.type,
      bankName: update.bankName,
      last4: update.last4 ?? update.accountTail,
      amount: update.amount,
      referenceId: update.referenceId ?? (update.type == SmsUpdateType.cardSpend
          ? 'event:${update.source}:${update.smsId}:${update.smsDateMs}' : null),
      smsDateMs: update.smsDateMs,
      txDate: update.txDate,
    );
  }

  /// Evaluates whether a `CC Payment` confirmation SMS may be queued/applied
  /// against [cards].
  static SmsPaymentGuardResult evaluatePayment({
    required SmsParsedUpdate update,
    required String dedupeKey,
    required List<CreditCardEntry> cards,
    required Map<String, String> processedStatuses,
    DateTime? now,
  }) {
    final tail = update.last4?.trim();
    if (tail == null || tail.length != 4) {
      return SmsPaymentGuardResult(
        allowed: false,
        skipReason: SmsSkipReasons.missingExactCardLast4,
        dedupeKey: dedupeKey,
      );
    }

    final card = BankBalanceEngine.matchCreditCard(
      cards,
      bankName: update.bankName,
      last4: tail,
      requireExactLast4: true,
    );
    if (card == null) {
      return SmsPaymentGuardResult(
        allowed: false,
        skipReason: SmsSkipReasons.accountTailNotFound,
        dedupeKey: dedupeKey,
      );
    }

    final status = processedStatuses[dedupeKey];
    if (status == 'reverted') {
      return SmsPaymentGuardResult(
        allowed: false,
        card: card,
        skipReason: SmsSkipReasons.alreadyReverted,
        dedupeKey: dedupeKey,
      );
    }
    if (status == 'dismissed') {
      return SmsPaymentGuardResult(
        allowed: false,
        card: card,
        skipReason: SmsSkipReasons.alreadyDismissed,
        dedupeKey: dedupeKey,
      );
    }
    if (status == 'applied') {
      return SmsPaymentGuardResult(
        allowed: false,
        card: card,
        skipReason: SmsSkipReasons.alreadyApplied,
        dedupeKey: dedupeKey,
      );
    }

    final smsDate = DateTime.fromMillisecondsSinceEpoch(update.smsDateMs);
    if (card.manualBillAnchorAt != null &&
        !smsDate.isAfter(card.manualBillAnchorAt!)) {
      return SmsPaymentGuardResult(
        allowed: false,
        card: card,
        skipReason: SmsSkipReasons.beforeManualEdit,
        dedupeKey: dedupeKey,
      );
    }

    final stmtStart = BillingCycleUtils.dayOnly(
      card.activeStatementDate ??
          BillingCycleUtils.lastStatementDate(card.statementDay, now),
    );
    if (smsDate.isBefore(stmtStart)) {
      return SmsPaymentGuardResult(
        allowed: false,
        card: card,
        skipReason: SmsSkipReasons.beforeStatementDate,
        dedupeKey: dedupeKey,
      );
    }

    return SmsPaymentGuardResult(
      allowed: true,
      card: card,
      dedupeKey: dedupeKey,
    );
  }
}
