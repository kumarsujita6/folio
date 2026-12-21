import 'package:material_ui/material_ui.dart';

/// Descriptor for one of Folio's 10 built-in procedural luxury card skins.
/// Zero third-party logos or copyrighted artwork.
class CardSkin {
  const CardSkin({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.gradientColors,
    required this.accentColor,
    required this.textColor,
    required this.subtleTextColor,
    required this.chipColors,
    required this.rimColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<Color> gradientColors;
  final Color accentColor;
  final Color textColor;
  final Color subtleTextColor;
  final List<Color> chipColors;
  final Color rimColor;
}

/// Registry of all 10 procedural skins + Smart Auto-Match keyword engine.
abstract final class CardSkins {
  static const CardSkin midnightCyber = CardSkin(
    id: 'midnight_cyber',
    name: 'Midnight Cyber',
    subtitle: 'Indigo \u00B7 Circuit',
    gradientColors: [Color(0xFF1A1F4A), Color(0xFF0D1026), Color(0xFF05060C)],
    accentColor: Color(0xFF7B8FFF),
    textColor: Color(0xFFF3F5FF),
    subtleTextColor: Color(0xFFA7B1E3),
    chipColors: [Color(0xFFE7CE92), Color(0xFFB5924E)],
    rimColor: Color(0x448CA0FF),
  );

  static const CardSkin royalSapphire = CardSkin(
    id: 'royal_sapphire',
    name: 'Royal Sapphire',
    subtitle: 'Cobalt \u00B7 Vector',
    gradientColors: [Color(0xFF1447B8), Color(0xFF0A2463), Color(0xFF05112E)],
    accentColor: Color(0xFF6FA8FF),
    textColor: Color(0xFFF5F8FF),
    subtleTextColor: Color(0xFFB5CCFA),
    chipColors: [Color(0xFFE5EAF2), Color(0xFF9AA5B8)],
    rimColor: Color(0x447FB3FF),
  );

  static const CardSkin crimsonSilk = CardSkin(
    id: 'crimson_silk',
    name: 'Crimson Silk',
    subtitle: 'Maroon \u00B7 Ribbon',
    gradientColors: [Color(0xFF7C1732), Color(0xFF3E091A), Color(0xFF120408)],
    accentColor: Color(0xFFF28AA4),
    textColor: Color(0xFFFFF4F6),
    subtleTextColor: Color(0xFFE4B4C1),
    chipColors: [Color(0xFFEAD19A), Color(0xFFAD8742)],
    rimColor: Color(0x40FF9CB5),
  );

  static const CardSkin brushedObsidian = CardSkin(
    id: 'brushed_obsidian',
    name: 'Brushed Obsidian',
    subtitle: 'Metal \u00B7 Champagne',
    gradientColors: [Color(0xFF282A30), Color(0xFF141519), Color(0xFF0A0A0D)],
    accentColor: Color(0xFFD9B878),
    textColor: Color(0xFFEBCA8B),
    subtleTextColor: Color(0xFFB7A27A),
    chipColors: [Color(0xFFECDCAD), Color(0xFFA88644)],
    rimColor: Color(0x38D9B878),
  );

  static const CardSkin oceanicSlate = CardSkin(
    id: 'oceanic_slate',
    name: 'Oceanic Slate',
    subtitle: 'Navy \u00B7 Teal',
    gradientColors: [Color(0xFF0D2847), Color(0xFF0C5266), Color(0xFF061B29)],
    accentColor: Color(0xFF4FD1C5),
    textColor: Color(0xFFF0FDFA),
    subtleTextColor: Color(0xFFA5E3DD),
    chipColors: [Color(0xFFE6EDF2), Color(0xFF93A5B1)],
    rimColor: Color(0x405EEAD4),
  );

  static const CardSkin terracottaGlow = CardSkin(
    id: 'terracotta_glow',
    name: 'Terracotta Glow',
    subtitle: 'Amber \u00B7 Radial',
    gradientColors: [Color(0xFFB44A1D), Color(0xFF4B1E12), Color(0xFF170B08)],
    accentColor: Color(0xFFFFA96C),
    textColor: Color(0xFFFFF6F0),
    subtleTextColor: Color(0xFFF1C5A8),
    chipColors: [Color(0xFFF0D7A0), Color(0xFFB48C48)],
    rimColor: Color(0x44FFB078),
  );

  static const CardSkin emeraldCarbon = CardSkin(
    id: 'emerald_carbon',
    name: 'Emerald Carbon',
    subtitle: 'Forest \u00B7 Hex Weave',
    gradientColors: [Color(0xFF0E4032), Color(0xFF08241C), Color(0xFF040E0B)],
    accentColor: Color(0xFF4ADE80),
    textColor: Color(0xFFF0FDF4),
    subtleTextColor: Color(0xFFA7E6BE),
    chipColors: [Color(0xFFE8D39E), Color(0xFFA78A47)],
    rimColor: Color(0x3E4ADE80),
  );

  static const CardSkin matteGold = CardSkin(
    id: 'matte_gold',
    name: 'Matte Gold',
    subtitle: 'Brushed \u00B7 Bronze',
    gradientColors: [Color(0xFFCFA85A), Color(0xFF977030), Color(0xFF4B3513)],
    accentColor: Color(0xFFFCE6AE),
    textColor: Color(0xFF1E1405),
    subtleTextColor: Color(0xFF3E2A0C),
    chipColors: [Color(0xFFF2F4F8), Color(0xFFA7AFBC)],
    rimColor: Color(0x66FFF0C4),
  );

  static const CardSkin arcticSilver = CardSkin(
    id: 'arctic_silver',
    name: 'Arctic Silver',
    subtitle: 'Frosted \u00B7 Slate',
    gradientColors: [Color(0xFFDDE3EC), Color(0xFFAEB9C9), Color(0xFF6B778B)],
    accentColor: Color(0xFFFFFFFF),
    textColor: Color(0xFF121826),
    subtleTextColor: Color(0xFF334155),
    chipColors: [Color(0xFFE5CC8C), Color(0xFF9C7E39)],
    rimColor: Color(0x7AFFFFFF),
  );

  static const CardSkin velvetViolet = CardSkin(
    id: 'velvet_violet',
    name: 'Velvet Violet',
    subtitle: 'Plum \u00B7 Mesh Orb',
    gradientColors: [Color(0xFF4C1D6E), Color(0xFF230C38), Color(0xFF0A0512)],
    accentColor: Color(0xFFC084FC),
    textColor: Color(0xFFFAF5FF),
    subtleTextColor: Color(0xFFD8B4FE),
    chipColors: [Color(0xFFEBECF2), Color(0xFF9EA5B5)],
    rimColor: Color(0x44C084FC),
  );

  static const List<CardSkin> all = [
    midnightCyber,
    royalSapphire,
    crimsonSilk,
    brushedObsidian,
    oceanicSlate,
    terracottaGlow,
    emeraldCarbon,
    matteGold,
    arcticSilver,
    velvetViolet,
  ];

  static final Map<String, CardSkin> _byId = {
    for (final skin in all) skin.id: skin,
  };

  /// Looks up a skin by ID, falling back to [midnightCyber].
  static CardSkin byId(String id) => _byId[id] ?? midnightCyber;

  /// Smart Auto-Match keyword engine suggesting a luxury skin based on issuer
  /// or product name -- strictly procedural with zero copyrighted assets.
  static String suggestSkinId({
    required String institutionName,
    String productName = '',
  }) {
    final hay = '${institutionName.toLowerCase()} ${productName.toLowerCase()}';

    // HDFC variants
    if (hay.contains('hdfc')) {
      if (hay.contains('infinia') ||
          hay.contains('diners') ||
          hay.contains('black') ||
          hay.contains('regalia gold')) {
        return brushedObsidian.id;
      }
      if (hay.contains('millennia') ||
          hay.contains('moneyback') ||
          hay.contains('freedom') ||
          hay.contains('tata neu')) {
        return midnightCyber.id;
      }
      return royalSapphire.id;
    }

    // Axis / Kotak -> Crimson Silk
    if (hay.contains('axis') ||
        hay.contains('kotak') ||
        hay.contains('burgundy') ||
        hay.contains('magnus')) {
      if (hay.contains('atlas') || hay.contains('horizon')) {
        return brushedObsidian.id;
      }
      return crimsonSilk.id;
    }

    // SBI -> Oceanic Slate
    if (hay.contains('sbi') ||
        hay.contains('state bank') ||
        hay.contains('cashback') ||
        hay.contains('simplyclick')) {
      return oceanicSlate.id;
    }

    // ICICI -> Terracotta Glow
    if (hay.contains('icici') ||
        hay.contains('amazon pay') ||
        hay.contains('sapphiro') ||
        hay.contains('coral')) {
      if (hay.contains('emeralde')) return emeraldCarbon.id;
      return terracottaGlow.id;
    }

    // Amex -> Matte Gold / Arctic Silver
    if (hay.contains('amex') || hay.contains('american express')) {
      if (hay.contains('plat') || hay.contains('smartearn')) {
        return arcticSilver.id;
      }
      return matteGold.id;
    }

    // Metal / Premium cues
    if (hay.contains('onecard') ||
        hay.contains('one card') ||
        hay.contains('cred') ||
        hay.contains('metal') ||
        hay.contains('obsidian')) {
      return brushedObsidian.id;
    }

    if (hay.contains('gold') || hay.contains('au ') || hay.contains('idfc')) {
      if (hay.contains('idfc') && hay.contains('wealth')) {
        return brushedObsidian.id;
      }
      return hay.contains('gold') ? matteGold.id : velvetViolet.id;
    }

    if (hay.contains('emerald') ||
        hay.contains('standard chartered') ||
        hay.contains('scapia') ||
        hay.contains('federal') ||
        hay.contains('canara')) {
      return emeraldCarbon.id;
    }

    if (hay.contains('indusind') ||
        hay.contains('yes bank') ||
        hay.contains('bob') ||
        hay.contains('baroda') ||
        hay.contains('pnb')) {
      return royalSapphire.id;
    }

    if (hay.contains('hsbc') ||
        hay.contains('rbl') ||
        hay.contains('slice') ||
        hay.contains('jupiter') ||
        hay.contains('fi ')) {
      return velvetViolet.id;
    }

    if (hay.contains('citi') || hay.contains('union') || hay.contains('silver')) {
      return arcticSilver.id;
    }

    return midnightCyber.id;
  }
}
