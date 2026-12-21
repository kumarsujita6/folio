import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/cards/skins/card_skin.dart';

void main() {
  group('CardSkins', () {
    test('registers all 10 unique built-in luxury procedural skins', () {
      expect(CardSkins.all.length, 10);
      final ids = CardSkins.all.map((s) => s.id).toSet();
      expect(
        ids,
        containsAll({
          'midnight_cyber',
          'royal_sapphire',
          'crimson_silk',
          'brushed_obsidian',
          'oceanic_slate',
          'terracotta_glow',
          'emerald_carbon',
          'matte_gold',
          'arctic_silver',
          'velvet_violet',
        }),
      );
    });

    test('auto-matches major issuers accurately', () {
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'HDFC',
          productName: 'Millennia',
        ),
        'midnight_cyber',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'HDFC Bank',
          productName: 'Regalia',
        ),
        'royal_sapphire',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'HDFC',
          productName: 'Infinia Metal',
        ),
        'brushed_obsidian',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'Axis Bank',
          productName: 'Burgundy',
        ),
        'crimson_silk',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'SBI',
          productName: 'Cashback',
        ),
        'oceanic_slate',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'ICICI',
          productName: 'Amazon Pay',
        ),
        'terracotta_glow',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'Amex',
          productName: 'Gold Charge',
        ),
        'matte_gold',
      );
      expect(
        CardSkins.suggestSkinId(
          institutionName: 'Unknown Cooperative',
          productName: 'Standard',
        ),
        'midnight_cyber',
      );
    });

    test('falls back to midnight_cyber for unknown skin id', () {
      expect(CardSkins.byId('non_existent').id, 'midnight_cyber');
    });
  });
}
