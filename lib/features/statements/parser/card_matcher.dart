import '../../banks/domain/bank_balance_engine.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Matches extracted statement text (and filename) against the user's saved
/// credit cards using exact last-4 digits first.
///
/// Multi-card safety rule: when multiple cards belong to the same bank, bank
/// name alone NEVER auto-links a statement. An exact `last4` match from the PDF
/// text or filename is strictly required; otherwise `null` is returned so the
/// user explicitly selects the card in ReviewStatementSheet.
abstract final class CardAutoMatcher {
  static CardMatchResult? match({
    required String text,
    required ParsedStatementHeader header,
    required List<CardMatchCandidate> candidates,
    String? fileName,
  }) {
    if (candidates.isEmpty) return null;

    final lower = text.toLowerCase();
    final detectedBank = header.detectedBank ?? StatementTextUtils.detectBank(text);
    final fileLast4 = StatementTextUtils.extractLast4FromFileName(fileName);
    final resolvedLast4 = header.last4 ?? fileLast4;

    // 1. Exact last-4 pass (strongest signal; bank name resolves cross-bank collisions).
    CardMatchResult? bestExact;
    for (final card in candidates) {
      final matchesHeaderOrFile =
          resolvedLast4 != null && resolvedLast4 == card.last4;
      final matchesMaskedInText = !matchesHeaderOrFile &&
          RegExp('[xX*\u2022\\s-]${RegExp.escape(card.last4)}\\b')
              .hasMatch(text);
      if (!matchesHeaderOrFile && !matchesMaskedInText) continue;

      var score = matchesHeaderOrFile ? 100 : 75;
      final reasons = <String>['Card \u2022\u2022 ${card.last4}'];

      final bankMatches = detectedBank != null &&
          BankBalanceEngine.banksCompatible(card.bankName, detectedBank);
      if (bankMatches) {
        score += 30;
        reasons.add('$detectedBank bank');
      } else if (card.bankName.trim().length >= 3 &&
          lower.contains(card.bankName.toLowerCase().trim())) {
        score += 20;
        reasons.add(card.bankName);
      }

      if (bestExact == null || score > bestExact.score) {
        bestExact = CardMatchResult(
          cardId: card.id,
          score: score,
          reason: reasons.join(' \u00B7 '),
        );
      }
    }
    if (bestExact != null) return bestExact;

    // 2. No exact last-4 matched anywhere in PDF text or filename.
    // Never auto-link by bank name when multiple cards belong to that bank
    // (or when the bank is unknown and multiple cards exist).
    if (detectedBank != null) {
      final bankMatches = candidates
          .where((c) => BankBalanceEngine.banksCompatible(c.bankName, detectedBank))
          .toList();
      if (bankMatches.length == 1) {
        final only = bankMatches.first;
        return CardMatchResult(
          cardId: only.id,
          score: 30,
          reason: '$detectedBank bank',
        );
      }
      return null;
    }

    return null;
  }
}
