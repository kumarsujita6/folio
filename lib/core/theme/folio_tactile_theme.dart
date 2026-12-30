import 'package:material_ui/material_ui.dart';

/// Unified Warm Alabaster (Light) and True AMOLED (Dark) tactile fintech palette.
/// FolioTheme adapts secondary text and adds an edge to white accent labels.
@immutable
class FolioTactilePalette extends ThemeExtension<FolioTactilePalette> {
  const FolioTactilePalette({
    required this.canvas,
    required this.surface,
    required this.surfaceBorder,
    required this.tile,
    required this.operatorTile,
    required this.operatorText,
    required this.textPrimary,
    required this.textMuted,
    required this.textDecimal,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.danger,
    required this.dockBackground,
    required this.dockBorder,
    required this.pocketLeather,
    required this.inverseButtonBg,
    required this.inverseButtonFg,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceBorder;
  final Color tile;
  final Color operatorTile;
  final Color operatorText;
  final Color textPrimary;
  final Color textMuted;
  final Color textDecimal;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color danger;
  final Color dockBackground;
  final Color dockBorder;
  final Color pocketLeather;
  final Color inverseButtonBg;
  final Color inverseButtonFg;

  static const FolioTactilePalette light = FolioTactilePalette(
    canvas: Color(0xFFFAF8F5),
    surface: Color(0xFFFFFFFF),
    surfaceBorder: Color(0xFFECE7E0),
    tile: Color(0xFFF3EFEA),
    operatorTile: Color(0xFFFFEFE6),
    operatorText: Color(0xFFE0480C),
    textPrimary: Color(0xFF161618),
    textMuted: Color(0xFF78736D),
    textDecimal: Color(0xFFB5B0A8),
    accent: Color(0xFFFF5C1A),
    accentSoft: Color(0xFFFFCDB8),
    success: Color(0xFF16A34A),
    danger: Color(0xFFDC2626),
    dockBackground: Color(0xFFF7F5F2),
    dockBorder: Color(0xFFEAE5DF),
    pocketLeather: Color(0xFF1B202C),
    inverseButtonBg: Color(0xFF18181B),
    inverseButtonFg: Color(0xFFFFFFFF),
  );

  static const FolioTactilePalette dark = FolioTactilePalette(
    canvas: Color(0xFF000000),
    surface: Color(0xFF131317),
    surfaceBorder: Color(0xFF25242B),
    tile: Color(0xFF1D1C22),
    operatorTile: Color(0xFF2B1A13),
    operatorText: Color(0xFFFF834F),
    textPrimary: Color(0xFFF7F5F2),
    textMuted: Color(0xFF9C9690),
    textDecimal: Color(0xFF66625E),
    accent: Color(0xFFFF5C1A),
    accentSoft: Color(0xFF4D2415),
    success: Color(0xFF22C55E),
    danger: Color(0xFFF87171),
    dockBackground: Color(0xFF121216),
    dockBorder: Color(0xFF26252C),
    pocketLeather: Color(0xFF1C2333),
    inverseButtonBg: Color(0xFFF7F5F2),
    inverseButtonFg: Color(0xFF141418),
  );

  static FolioTactilePalette of(BuildContext context) {
    final ext = Theme.of(context).extension<FolioTactilePalette>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  static ThemeData buildLightTheme({String? fontFamily}) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: light.canvas,
      canvasColor: light.canvas,
      colorScheme: ColorScheme.light(
        primary: light.accent,
        onPrimary: Colors.white,
        secondary: light.textPrimary,
        onSecondary: Colors.white,
        surface: light.surface,
        onSurface: light.textPrimary,
        error: light.danger,
        onError: Colors.white,
        outline: light.surfaceBorder,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: light.canvas,
        foregroundColor: light.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: light.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: light.canvas,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[light],
    );
  }

  static ThemeData buildDarkTheme({String? fontFamily}) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: dark.canvas,
      canvasColor: dark.canvas,
      colorScheme: ColorScheme.dark(
        primary: dark.accent,
        onPrimary: Colors.white,
        secondary: dark.textPrimary,
        onSecondary: dark.canvas,
        surface: dark.surface,
        onSurface: dark.textPrimary,
        error: dark.danger,
        onError: dark.canvas,
        outline: dark.surfaceBorder,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark.canvas,
        foregroundColor: dark.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark.canvas,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[dark],
    );
  }

  @override
  FolioTactilePalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceBorder,
    Color? tile,
    Color? operatorTile,
    Color? operatorText,
    Color? textPrimary,
    Color? textMuted,
    Color? textDecimal,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? danger,
    Color? dockBackground,
    Color? dockBorder,
    Color? pocketLeather,
    Color? inverseButtonBg,
    Color? inverseButtonFg,
  }) {
    return FolioTactilePalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      tile: tile ?? this.tile,
      operatorTile: operatorTile ?? this.operatorTile,
      operatorText: operatorText ?? this.operatorText,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      textDecimal: textDecimal ?? this.textDecimal,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      dockBackground: dockBackground ?? this.dockBackground,
      dockBorder: dockBorder ?? this.dockBorder,
      pocketLeather: pocketLeather ?? this.pocketLeather,
      inverseButtonBg: inverseButtonBg ?? this.inverseButtonBg,
      inverseButtonFg: inverseButtonFg ?? this.inverseButtonFg,
    );
  }

  @override
  FolioTactilePalette lerp(covariant ThemeExtension<FolioTactilePalette>? other, double t) {
    if (other is! FolioTactilePalette) return this;
    return FolioTactilePalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      operatorTile: Color.lerp(operatorTile, other.operatorTile, t)!,
      operatorText: Color.lerp(operatorText, other.operatorText, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDecimal: Color.lerp(textDecimal, other.textDecimal, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dockBackground: Color.lerp(dockBackground, other.dockBackground, t)!,
      dockBorder: Color.lerp(dockBorder, other.dockBorder, t)!,
      pocketLeather: Color.lerp(pocketLeather, other.pocketLeather, t)!,
      inverseButtonBg: Color.lerp(inverseButtonBg, other.inverseButtonBg, t)!,
      inverseButtonFg: Color.lerp(inverseButtonFg, other.inverseButtonFg, t)!,
    );
  }
}
