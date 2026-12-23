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
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double card = 22.0;
  static const double sheet = 28.0;
  static const double pill = 999.0;
}

/// Hairline 1.0dp alpha borders stepped for AMOLED dark vault and light mode.
abstract final class FolioBorders {
  static const double hairline = 1.0;

  /// Subtle white alpha (`0.08`) on pure `#000000` AMOLED dark surfaces.
  static const Color darkDefault = Color(0x14FFFFFF);

  /// Elevated/focused white alpha (`0.14`) for active pills, toasts, and rings.
  static const Color darkFocused = Color(0x24FFFFFF);

  /// Subtle dark alpha (`0.08`) in Light mode.
  static const Color lightDefault = Color(0x140D0F14);

  /// Elevated/focused dark alpha (`0.14`) in Light mode.
  static const Color lightFocused = Color(0x240D0F14);

  static Color of(Brightness brightness) =>
      brightness == Brightness.dark ? darkDefault : lightDefault;

  static Color focusedOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkFocused : lightFocused;

  static BorderSide side(Brightness brightness, {bool focused = false}) =>
      BorderSide(
        color: focused ? focusedOf(brightness) : of(brightness),
        width: hairline,
      );

  static Border all(Brightness brightness, {bool focused = false}) =>
      Border.fromBorderSide(side(brightness, focused: focused));
}

/// Stepped AMOLED dark (`#000000` scaffold) and crisp Light mode surfaces.
abstract final class FolioSurfaces {
  // Pure pitch-black AMOLED dark vault with clearly stepped elevation layers.
  static const Color darkScaffold = Color(0xFF000000);
  static const Color darkSurface1 = Color(0xFF0B0B0F);
  static const Color darkSurface2 = Color(0xFF14141B);
  static const Color darkSurface3 = Color(0xFF1E1E28);

  // Crisp minimalist Light surfaces.
  static const Color lightScaffold = Color(0xFFF5F6F8);
  static const Color lightSurface1 = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFECEEF3);
  static const Color lightSurface3 = Color(0xFFE3E6ED);

  static Color scaffoldOf(Brightness brightness) =>
      brightness == Brightness.dark ? darkScaffold : lightScaffold;

  static Color surface1Of(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface1 : lightSurface1;

  static Color surface2Of(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface2 : lightSurface2;

  static Color surface3Of(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface3 : lightSurface3;
}

/// Bundled local typography constants (SIL OFL Inter — zero network fetches).
abstract final class FolioTypography {
  static const String fontFamily = 'Inter';

  /// Slightly tightened tracking multiplier (`-0.028em`) for large balances.
  static const double displayTrackingEm = -0.028;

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
