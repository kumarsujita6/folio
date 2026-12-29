import '../../banks/domain/bank_balance_engine.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';

/// A bank can disambiguate a verified tail, never replace it.
abstract final class CardAutoMatcher {
  static CardMatchResult? match({
    required String text,
    required ParsedStatementHeader header,
    required List<CardMatchCandidate> candidates,
    String? fileName,
  }) {
    if (candidates.isEmpty) return null;

    final tail =
        header.last4 ??
        StatementTextUtils.extractLast4(text) ??
        StatementTextUtils.extractLast4FromFileName(fileName);
    if (tail == null) return null;

    final bank = header.detectedBank ?? StatementTextUtils.detectBank(text);
    final matches = candidates.where(
      (card) =>
          card.last4 == tail &&
          (bank == null ||
              BankBalanceEngine.banksCompatible(card.bankName, bank)),
    );
    if (matches.length != 1) return null;
    final bankSuffix = bank == null ? '' : ' \u00B7 $bank bank';
    return CardMatchResult(
      cardId: matches.single.id,
      score: bank == null ? 100 : 130,
      reason: 'Card \u2022\u2022 $tail$bankSuffix',
    );
  }
}
