import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'folio_colors.dart';

abstract final class FolioTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: FolioColors.champagneGold,
      onPrimary: Color(0xFF14110B),
      secondary: FolioColors.accentIndigo,
      onSecondary: Colors.white,
      surface: FolioSurfaces.darkSurface1,
      onSurface: FolioColors.darkTextPrimary,
      error: FolioColors.rose,
      onError: Color(0xFF160809),
      outline: FolioBorders.darkDefault,
      outlineVariant: FolioBorders.darkFocused,
      surfaceContainerLow: FolioSurfaces.darkSurface1,
      surfaceContainer: FolioSurfaces.darkSurface2,
      surfaceContainerHigh: FolioSurfaces.darkSurface2,
      surfaceContainerHighest: FolioSurfaces.darkSurface3,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: FolioTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: FolioSurfaces.darkScaffold,
      canvasColor: FolioSurfaces.darkScaffold,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: FolioSurfaces.darkScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: FolioSurfaces.darkSurface1,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.darkTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: FolioTypography.trackingPx(22, -0.02),
        ),
      ),
      cardTheme: CardThemeData(
        color: FolioSurfaces.darkSurface1,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.lg),
          side: FolioBorders.side(Brightness.dark),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: FolioSurfaces.darkSurface1,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: FolioSurfaces.darkSurface1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(FolioRadius.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FolioSurfaces.darkSurface3,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.card),
          side: FolioBorders.side(Brightness.dark, focused: true),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FolioBorders.darkDefault,
        thickness: FolioBorders.hairline,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FolioSurfaces.darkSurface2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FolioSpacing.md,
          vertical: FolioSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: FolioBorders.side(Brightness.dark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: FolioBorders.side(Brightness.dark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: const BorderSide(
            color: FolioColors.champagneGold,
            width: 1.2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: const BorderSide(color: FolioColors.rose),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: const BorderSide(color: FolioColors.rose, width: 1.2),
        ),
        labelStyle: const TextStyle(color: FolioColors.darkTextSecondary),
        hintStyle: const TextStyle(color: FolioColors.darkTextMuted),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        backgroundColor: FolioSurfaces.darkSurface1,
        surfaceTintColor: Colors.transparent,
        indicatorColor: FolioColors.champagneGold.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: 0.1,
            color: selected
                ? FolioColors.champagneGold
                : FolioColors.darkTextMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FolioSurfaces.darkSurface2,
        contentTextStyle: const TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.darkTextPrimary,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.md),
          side: FolioBorders.side(Brightness.dark, focused: true),
        ),
      ),
      textTheme: _buildTextTheme(
        FolioColors.darkTextPrimary,
        FolioColors.darkTextSecondary,
      ),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: Color(0xFF111318),
      onPrimary: Colors.white,
      secondary: FolioColors.accentIndigo,
      onSecondary: Colors.white,
      surface: FolioSurfaces.lightSurface1,
      onSurface: FolioColors.lightTextPrimary,
      error: FolioColors.roseLight,
      onError: Colors.white,
      outline: FolioBorders.lightDefault,
      outlineVariant: FolioBorders.lightFocused,
      surfaceContainerLow: FolioSurfaces.lightSurface1,
      surfaceContainer: FolioSurfaces.lightSurface2,
      surfaceContainerHigh: FolioSurfaces.lightSurface2,
      surfaceContainerHighest: FolioSurfaces.lightSurface3,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: FolioTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: FolioSurfaces.lightScaffold,
      canvasColor: FolioSurfaces.lightScaffold,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: FolioSurfaces.lightScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: FolioSurfaces.lightSurface1,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.lightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: FolioTypography.trackingPx(22, -0.02),
        ),
      ),
      cardTheme: CardThemeData(
        color: FolioSurfaces.lightSurface1,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.lg),
          side: FolioBorders.side(Brightness.light),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: FolioSurfaces.lightSurface1,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: FolioSurfaces.lightSurface1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(FolioRadius.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FolioSurfaces.lightSurface1,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.card),
          side: FolioBorders.side(Brightness.light, focused: true),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FolioBorders.lightDefault,
        thickness: FolioBorders.hairline,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FolioSurfaces.lightSurface2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FolioSpacing.md,
          vertical: FolioSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: FolioBorders.side(Brightness.light),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: FolioBorders.side(Brightness.light),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: const BorderSide(color: Color(0xFF111318), width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: const BorderSide(color: FolioColors.roseLight),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          borderSide: const BorderSide(color: FolioColors.roseLight, width: 1.2),
        ),
        labelStyle: const TextStyle(color: FolioColors.lightTextSecondary),
        hintStyle: const TextStyle(color: FolioColors.lightTextMuted),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        backgroundColor: FolioSurfaces.lightSurface1,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF111318).withValues(alpha: 0.08),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: 0.1,
            color: selected
                ? FolioColors.lightTextPrimary
                : FolioColors.lightTextMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF16181F),
        contentTextStyle: const TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.md),
        ),
      ),
      textTheme: _buildTextTheme(
        FolioColors.lightTextPrimary,
        FolioColors.lightTextSecondary,
      ),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: FolioTypography.trackingPx(
          34,
          FolioTypography.displayTrackingEm,
        ),
        height: 1.12,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineSmall: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: FolioTypography.trackingPx(22, -0.02),
      ),
      titleLarge: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: FolioTypography.trackingPx(18, -0.015),
      ),
      titleMedium: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      bodyMedium: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: secondary,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      bodySmall: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: secondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelSmall: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: secondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: FolioTypography.trackingPx(
          11,
          FolioTypography.microLabelTrackingEm,
        ),
      ),
    );
  }
}

/// Convenience extension to pick stepped surfaces, hairline borders, and
/// semantic accents based on current brightness.
extension FolioThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get folioScaffold =>
      isDark ? FolioSurfaces.darkScaffold : FolioSurfaces.lightScaffold;
  Color get folioSurface =>
      isDark ? FolioSurfaces.darkSurface1 : FolioSurfaces.lightSurface1;
  Color get folioSurface1 => folioSurface;
  Color get folioElevated =>
      isDark ? FolioSurfaces.darkSurface2 : FolioSurfaces.lightSurface2;
  Color get folioSurface2 => folioElevated;
  Color get folioSurface3 =>
      isDark ? FolioSurfaces.darkSurface3 : FolioSurfaces.lightSurface3;
  Color get folioBorder =>
      isDark ? FolioBorders.darkDefault : FolioBorders.lightDefault;
  Color get folioBorderFocused =>
      isDark ? FolioBorders.darkFocused : FolioBorders.lightFocused;
  Color get folioTextPrimary =>
      isDark ? FolioColors.darkTextPrimary : FolioColors.lightTextPrimary;
  Color get folioTextSecondary =>
      isDark ? FolioColors.darkTextSecondary : FolioColors.lightTextSecondary;
  Color get folioTextMuted =>
      isDark ? FolioColors.darkTextMuted : FolioColors.lightTextMuted;
  Color get folioAccent =>
      isDark ? FolioColors.champagneGold : const Color(0xFF111318);
  Color get folioSuccess =>
      isDark ? FolioColors.emerald : FolioColors.emeraldLight;
  Color get folioWarning =>
      isDark ? FolioColors.amber : FolioColors.amberLight;
  Color get folioError =>
      isDark ? FolioColors.rose : FolioColors.roseLight;
}
