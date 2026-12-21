import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Matches extracted statement text against the user's saved credit cards
/// using last-4 digits and bank/card keywords.
abstract final class CardAutoMatcher {
  static CardMatchResult? match({
    required String text,
    required ParsedStatementHeader header,
    required List<CardMatchCandidate> candidates,
  }) {
    if (candidates.isEmpty) return null;

    final lower = text.toLowerCase();
    final detectedBank = header.detectedBank ?? StatementTextUtils.detectBank(text);
    CardMatchResult? best;

    for (final card in candidates) {
      var score = 0;
      final reasons = <String>[];

      // Strongest signal: exact masked last-4 match in header or body.
      if (header.last4 != null && header.last4 == card.last4) {
        score += 100;
        reasons.add('last 4 \u2022\u2022 ${card.last4}');
      } else if (RegExp('[xX*\u2022\\s-]${RegExp.escape(card.last4)}\\b')
          .hasMatch(text)) {
        score += 75;
        reasons.add('card digits \u2022\u2022 ${card.last4}');
      }

      // Bank keyword match.
      final bankLower = card.bankName.toLowerCase().trim();
      if (detectedBank != null &&
          (bankLower.contains(detectedBank.toLowerCase()) ||
              detectedBank.toLowerCase().contains(bankLower))) {
        score += 30;
        reasons.add('$detectedBank bank');
      } else if (bankLower.length >= 3 && lower.contains(bankLower)) {
        score += 20;
        reasons.add(card.bankName);
      }

      // Card product name match.
      final cardTokens = card.cardName
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .where((t) => t.length >= 4);
      for (final token in cardTokens) {
        if (lower.contains(token)) {
          score += 10;
          reasons.add(card.cardName);
          break;
        }
      }

      if (score > 0 && (best == null || score > best.score)) {
        best = CardMatchResult(
          cardId: card.id,
          score: score,
          reason: reasons.join(' \u00B7 '),
        );
      }
    }

    return best;
  }
}
