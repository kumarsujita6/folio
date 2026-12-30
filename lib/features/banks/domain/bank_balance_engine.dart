import '../../../core/utils/money.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';

/// Outcome of attempting to apply a bank transaction or balance snapshot.
enum BankApplyOutcome {
  appliedSnapshot,
  appliedDelta,
  recordedOlderSnapshot,
  ignoredOlderThanBaseline,
  ignoredDuplicate,
  unmatchedAccount,
}

/// Pure helpers for Folio's auditable Snapshot + Delta bank balance ledger.
abstract final class BankBalanceEngine {
  /// Generates a deterministic deduplication key preventing double-counting:
  /// - Uses `referenceId` (UPI Ref / UTR) when available.
  /// - Otherwise buckets by minute (`txDate.millisecondsSinceEpoch ~/ 60000`).
  static String buildDedupeKey({
    required int accountId,
    required String direction,
    required double amount,
    String? referenceId,
    required DateTime txDate,
    String? manualNonce,
  }) {
    final normDir = direction.toLowerCase();
    final normAmt = amount.abs().toStringAsFixed(2);
    if (manualNonce != null && manualNonce.isNotEmpty) {
      return '$accountId|$normDir|$normAmt|manual:$manualNonce';
    }
    final cleanRef = referenceId?.trim().toUpperCase() ?? '';
    if (cleanRef.isNotEmpty) {
      return '$accountId|$normDir|$normAmt|ref:$cleanRef';
    }
    final minuteBucket = txDate.millisecondsSinceEpoch ~/ 60000;
    return '$accountId|$normDir|$normAmt|min:$minuteBucket';
  }

  /// Computes the next bank balance state applying Snapshot Priority first,
  /// then strict Delta Fallback (`txDate > balanceUpdatedAt`).
  static ({
    BankApplyOutcome outcome,
    double nextBalance,
    DateTime nextBalanceUpdatedAt,
    String nextSource,
    bool shouldInsertLedger,
  })
  evaluate({
    required BankAccountEntry account,
    required DateTime txDate,
    required double amount,
    required String direction, // 'debit' | 'credit'
    required double? balanceAfter,
    required String source, // 'sms' | 'imap' | 'manual'
    required bool isDuplicate,
  }) {
    if (isDuplicate) {
      return (
        outcome: BankApplyOutcome.ignoredDuplicate,
        nextBalance: account.currentBalance,
        nextBalanceUpdatedAt: account.balanceUpdatedAt,
        nextSource: account.lastBalanceSource,
        shouldInsertLedger: false,
      );
    }

    // 1. Snapshot Priority when Avl Bal / Available Balance is present.
    if (balanceAfter != null) {
      if (!txDate.isBefore(account.balanceUpdatedAt)) {
        return (
          outcome: BankApplyOutcome.appliedSnapshot,
          nextBalance: Money.exact(balanceAfter),
          nextBalanceUpdatedAt: txDate,
          nextSource: source == 'imap' ? 'imap' : 'sms_snapshot',
          shouldInsertLedger: true,
        );
      }
      // Record historical snapshot row without rewinding a newer balance.
      return (
        outcome: BankApplyOutcome.recordedOlderSnapshot,
        nextBalance: account.currentBalance,
        nextBalanceUpdatedAt: account.balanceUpdatedAt,
        nextSource: account.lastBalanceSource,
        shouldInsertLedger: true,
      );
    }

    // 2. Delta Fallback strictly requires txDate > balanceUpdatedAt.
    if (account.balanceKnown == false ||
        !txDate.isAfter(account.balanceUpdatedAt)) {
      return (
        outcome: BankApplyOutcome.ignoredOlderThanBaseline,
        nextBalance: account.currentBalance,
        nextBalanceUpdatedAt: account.balanceUpdatedAt,
        nextSource: account.lastBalanceSource,
        shouldInsertLedger: true,
      );
    }

    final signedDelta = direction.toLowerCase() == 'credit'
        ? amount.abs()
        : -amount.abs();
    return (
      outcome: BankApplyOutcome.appliedDelta,
      nextBalance: Money.exact(account.currentBalance + signedDelta),
      nextBalanceUpdatedAt: txDate,
      nextSource: source == 'manual'
          ? 'manual'
          : (source == 'imap' ? 'imap' : 'sms_delta'),
      shouldInsertLedger: true,
    );
  }

  /// Checks whether two bank names refer to the same Indian bank.
  static bool banksCompatible(String savedBankName, String parsedBank) {
    final s = savedBankName.toLowerCase();
    final p = parsedBank.toLowerCase();
    if (s.contains(p) || p.contains(s)) return true;
    const aliases = <String, List<String>>{
      'sbi': ['state bank', 'sbicard', 'sbi'],
      'bob': ['bank of baroda', 'bob'],
      'pnb': ['punjab national', 'pnb'],
      'iob': ['indian overseas bank', 'iob'],
      'ippb': ['india post', 'ippb'],
      'idfc': ['idfc first', 'idfc'],
      'canara': ['canara'],
      'union': ['union bank', 'uboi', 'ubin'],
      'federal': ['federal bank', 'fedbnk'],
      'kotak': ['kotak', 'kmbl'],
      'amex': ['american express', 'amex'],
      'indusind': ['indusind', 'indus'],
    };
    final list = aliases[p];
    if (list != null && list.any(s.contains)) return true;
    return false;
  }

  /// Matches a saved [BankAccountEntry] using bank compatibility plus exact
  /// 4-digit match OR unique 3-digit suffix match (e.g., ICICI `XX234` -> `1234`).
  ///
  /// Never silently falls back to a different account when [tailDigits] is
  /// present in the SMS.
  static BankAccountEntry? matchBankAccount(
    List<BankAccountEntry> banks, {
    required String bankName,
    String? tailDigits,
  }) {
    final tail = tailDigits?.trim();
    if (tail != null && tail.isNotEmpty) {
      if (tail.length == 4) {
        final exactBoth = banks
            .where(
              (b) => b.last4 == tail && banksCompatible(b.bankName, bankName),
            )
            .toList();
        if (exactBoth.length == 1) return exactBoth.first;
        final exactTail = banks.where((b) => b.last4 == tail).toList();
        if (exactTail.length == 1 &&
            banksCompatible(exactTail.first.bankName, bankName)) {
          return exactTail.first;
        }
        return null;
      }
      if (tail.length == 3) {
        final suffixMatches = banks
            .where(
              (b) =>
                  b.last4.endsWith(tail) &&
                  banksCompatible(b.bankName, bankName),
            )
            .toList();
        return suffixMatches.length == 1 ? suffixMatches.first : null;
      }
      return null;
    }

    final bankMatches = banks
        .where((b) => banksCompatible(b.bankName, bankName))
        .toList();
    return bankMatches.length == 1 ? bankMatches.first : null;
  }

  /// Matches a saved [CreditCardEntry] by bank compatibility and exact last 4.
  /// Never falls back to a different card when [last4] is present in the SMS.
  /// When [requireExactLast4] is true (always for `CC Payment` confirmations),
  /// missing or ambiguous `last4` strictly returns `null` to prevent cross-card
  /// pollution when multiple cards belong to the same bank.
  static CreditCardEntry? matchCreditCard(
    List<CreditCardEntry> cards, {
    required String bankName,
    String? last4,
    bool requireExactLast4 = false,
  }) {
    final tail = last4?.trim();
    if (tail != null && tail.length == 4) {
      final exactBoth = cards
          .where(
            (c) => c.last4 == tail && banksCompatible(c.bankName, bankName),
          )
          .toList();
      if (exactBoth.length == 1) return exactBoth.first;
      if (exactBoth.length > 1) return null;
      if (requireExactLast4) return null;
      final exactTail = cards.where((c) => c.last4 == tail).toList();
      if (exactTail.length == 1) return exactTail.first;
      return null;
    }
    if (requireExactLast4) return null;
    final bankMatches = cards
        .where((c) => banksCompatible(c.bankName, bankName))
        .toList();
    return bankMatches.length == 1 ? bankMatches.first : null;
  }

  /// Human-readable source label for Bank Balance badges.
  static String sourceBadge(String source) {
    return switch (source) {
      'sms_snapshot' || 'sms_delta' => 'SMS',
      'imap' => 'IMAP',
      _ => 'Manual',
    };
  }

  /// Compact relative timestamp (e.g., `Just now`, `5m ago`, `2h ago`, `23 Dec`).
  static String relativeTime(DateTime timestamp, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diff = ref.difference(timestamp);
    if (diff.inSeconds < 60 && !diff.isNegative) return 'just now';
    if (diff.inMinutes < 60 && !diff.isNegative) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24 && !diff.isNegative) return '${diff.inHours}h ago';
    if (diff.inDays < 7 && !diff.isNegative) return '${diff.inDays}d ago';
    return DueDateUtils.formatShort(timestamp);
  }
}
