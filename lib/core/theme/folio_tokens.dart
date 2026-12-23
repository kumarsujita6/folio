import 'package:material_ui/material_ui.dart';

/// Strict 4dp spacing scale used across all Folio screens, cards, and sheets.
abstract final class FolioSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

/// Centralized corner-radius scale for controls, tiles, cards, sheets, and pills.
abstract final class FolioRadius {
  static const double xs = 8.0;
  static const double iconBox = 10.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double tile = 18.0;
  static const double lg = 20.0;
  static const double card = 24.0;
  static const double sheet = 28.0;
  static const double dock = 32.0;
  static const double pill = 999.0;
}

/// Hairline 1.0dp alpha borders stepped for Obsidian dark and Porcelain light.
abstract final class FolioBorders {
  static const double hairline = 1.0;

  /// Subtle white alpha (`0.09`) on pure `#000000` AMOLED dark surfaces.
  static const Color darkDefault = Color(0x17FFFFFF);

  /// Elevated/focused white alpha (`0.16`) for active pills, toasts, and rings.
  static const Color darkFocused = Color(0x29FFFFFF);

  /// Frosted glass control border (`0.12` white).
  static const Color darkGlass = Color(0x1EFFFFFF);

  /// Luminous top-edge rim for floating frosted dock (`0.13` white).
  static const Color darkDockRim = Color(0x22FFFFFF);

  /// Subtle dark alpha (`0.06`) in Porcelain Light mode.
  static const Color lightDefault = Color(0x0F000000);

  /// Elevated/focused dark alpha (`0.12`) in Light mode.
  static const Color lightFocused = Color(0x1F000000);

  /// Frosted glass control border in Light mode.
  static const Color lightGlass = Color(0x14000000);

  /// Specular top-edge rim for floating frosted dock in Light mode.
  static const Color lightDockRim = Color(0xE6FFFFFF);

  static Color of(Brightness brightness) =>
      brightness == Brightness.dark ? darkDefault : lightDefault;

  static Color focusedOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkFocused : lightFocused;

  static Color glassOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkGlass : lightGlass;

  static BorderSide side(Brightness brightness, {bool focused = false}) =>
      BorderSide(
        color: focused ? focusedOf(brightness) : of(brightness),
        width: hairline,
      );

  static Border all(Brightness brightness, {bool focused = false}) =>
      Border.fromBorderSide(side(brightness, focused: focused));
}

/// Stepped Obsidian & Liquid Titanium (Dark) and Porcelain & Ink (Light) surfaces.
abstract final class FolioSurfaces {
  // Pure pitch-black AMOLED dark canvas with stepped elevated surfaces.
  static const Color darkScaffold = Color(0xFF000000);
  static const Color darkSurface1 = Color(0xFF0C0C10);
  static const Color darkSurface2 = Color(0xFF14141A);
  static const Color darkSurface3 = Color(0xFF1D1D25);
  static const Color darkGlass = Color(0x14FFFFFF);
  static const Color darkDock = Color(0xCC121218);

  // Porcelain & Ink light surfaces.
  static const Color lightScaffold = Color(0xFFF6F7F9);
  static const Color lightSurface1 = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFEEF0F4);
  static const Color lightSurface3 = Color(0xFFE4E7EE);
  static const Color lightGlass = Color(0xB8FFFFFF);
  static const Color lightDock = Color(0xD9FFFFFF);

  static Color scaffoldOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkScaffold : lightScaffold;

  static Color surface1Of(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface1 : lightSurface1;

  static Color surface2Of(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface2 : lightSurface2;

  static Color surface3Of(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface3 : lightSurface3;

  static Color glassOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkGlass : lightGlass;

  static Color dockOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkDock : lightDock;

  /// Diffused soft card shadows for Porcelain Light mode (`null` on pure AMOLED dark).
  static List<BoxShadow>? cardShadowOf(Brightness brightness) =>
      brightness == Brightness.dark
          ? null
          : const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ];
}

/// Bundled local typography constants (SIL OFL Inter — zero network fetches).
abstract final class FolioTypography {
  static const String fontFamily = 'Inter';

  /// Slightly tightened tracking multiplier (`-0.035em`) for large balances.
  static const double displayTrackingEm = -0.035;

  /// Clean subtle uppercase tracking multiplier (`+0.08em`) for micro labels.
  static const double microLabelTrackingEm = 0.08;

  static double trackingPx(double fontSize, double em) => fontSize * em;
}

/// Tabular numeral helper preserving any existing [FontFeature] entries.
extension FolioTextStyleX on TextStyle {
  TextStyle get tabular {
    final existing = fontFeatures;
    if (existing == null || existing.isEmpty) {
      return copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    }
    if (existing.any((f) => f.feature == 'tnum' && f.value == 1)) {
      return this;
    }
    return copyWith(
      fontFeatures: [...existing, const FontFeature.tabularFigures()],
    );
  }
}
