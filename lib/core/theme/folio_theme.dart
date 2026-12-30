import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'folio_colors.dart';

abstract final class FolioTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: FolioColors.darkPrimaryCta,
      onPrimary: FolioColors.darkOnPrimaryCta,
      primaryContainer: FolioSurfaces.darkSurface3,
      onPrimaryContainer: FolioColors.darkTextPrimary,
      secondary: FolioColors.champagneGold,
      onSecondary: FolioColors.darkOnPrimaryCta,
      secondaryContainer: FolioSurfaces.darkSurface2,
      onSecondaryContainer: FolioColors.darkTextPrimary,
      tertiary: FolioColors.silverAccent,
      onTertiary: FolioColors.darkOnPrimaryCta,
      tertiaryContainer: FolioSurfaces.darkSurface3,
      onTertiaryContainer: FolioColors.darkTextPrimary,
      surface: FolioSurfaces.darkSurface1,
      onSurface: FolioColors.darkTextPrimary,
      onSurfaceVariant: FolioColors.darkTextSecondary,
      error: FolioColors.rose,
      onError: Color(0xFF1A060A),
      outline: FolioBorders.darkDefault,
      outlineVariant: FolioBorders.darkFocused,
      surfaceContainerLowest: FolioSurfaces.darkScaffold,
      surfaceContainerLow: FolioSurfaces.darkSurface1,
      surfaceContainer: FolioSurfaces.darkSurface2,
      surfaceContainerHigh: FolioSurfaces.darkSurface2,
      surfaceContainerHighest: FolioSurfaces.darkSurface3,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      iconTheme: const IconThemeData(color: FolioColors.darkTextPrimary),
      fontFamily: FolioTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: FolioSurfaces.darkScaffold,
      canvasColor: FolioSurfaces.darkScaffold,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: FolioSurfaces.darkScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: FolioTypography.trackingPx(20, -0.025),
        ),
      ),
      cardTheme: CardThemeData(
        color: FolioSurfaces.darkSurface1,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.card),
          side: FolioBorders.side(Brightness.dark),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FolioColors.darkPrimaryCta,
          foregroundColor: FolioColors.darkOnPrimaryCta,
          disabledBackgroundColor: FolioSurfaces.darkSurface2,
          disabledForegroundColor: FolioColors.darkTextMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
          ),
          textStyle: const TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FolioColors.darkTextPrimary,
          side: const BorderSide(
            color: FolioBorders.darkGlass,
            width: FolioBorders.hairline,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
          ),
          textStyle: const TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FolioColors.darkTextPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
          ),
          textStyle: const TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: FolioColors.darkTextPrimary,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: FolioSurfaces.darkSurface2,
        selectedColor: FolioColors.darkPrimaryCta,
        disabledColor: FolioSurfaces.darkSurface1,
        labelStyle: const TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.darkTextPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.darkOnPrimaryCta,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(
          color: FolioBorders.darkDefault,
          width: FolioBorders.hairline,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.pill),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FolioColors.darkPrimaryCta,
        linearTrackColor: FolioSurfaces.darkSurface2,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: FolioColors.champagneGold,
        selectionColor: FolioColors.champagneGold.withValues(alpha: 0.25),
        selectionHandleColor: FolioColors.champagneGold,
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
        backgroundColor: FolioSurfaces.darkSurface2,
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
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: FolioBorders.side(Brightness.dark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: FolioBorders.side(Brightness.dark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: const BorderSide(
            color: FolioColors.champagneGold,
            width: 1.2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: const BorderSide(color: FolioColors.rose),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: const BorderSide(color: FolioColors.rose, width: 1.2),
        ),
        labelStyle: const TextStyle(color: FolioColors.darkTextSecondary),
        hintStyle: const TextStyle(color: FolioColors.darkTextMuted),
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
      primary: FolioColors.lightPrimaryCta,
      onPrimary: FolioColors.lightOnPrimaryCta,
      primaryContainer: FolioSurfaces.lightSurface2,
      onPrimaryContainer: FolioColors.lightTextPrimary,
      secondary: FolioColors.vermilion,
      onSecondary: FolioColors.lightOnPrimaryCta,
      secondaryContainer: FolioSurfaces.lightSurface2,
      onSecondaryContainer: FolioColors.lightTextPrimary,
      tertiary: FolioColors.lightTextSecondary,
      onTertiary: Colors.white,
      tertiaryContainer: FolioSurfaces.lightSurface3,
      onTertiaryContainer: FolioColors.lightTextPrimary,
      surface: FolioSurfaces.lightSurface1,
      onSurface: FolioColors.lightTextPrimary,
      onSurfaceVariant: FolioColors.lightTextSecondary,
      error: FolioColors.roseLight,
      onError: Colors.white,
      outline: FolioBorders.lightDefault,
      outlineVariant: FolioBorders.lightFocused,
      surfaceContainerLowest: FolioSurfaces.lightSurface1,
      surfaceContainerLow: FolioSurfaces.lightSurface1,
      surfaceContainer: FolioSurfaces.lightSurface2,
      surfaceContainerHigh: FolioSurfaces.lightSurface2,
      surfaceContainerHighest: FolioSurfaces.lightSurface3,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      iconTheme: const IconThemeData(color: FolioColors.lightTextPrimary),
      fontFamily: FolioTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: FolioSurfaces.lightScaffold,
      canvasColor: FolioSurfaces.lightScaffold,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: FolioSurfaces.lightScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: FolioTypography.trackingPx(20, -0.025),
        ),
      ),
      cardTheme: CardThemeData(
        color: FolioSurfaces.lightSurface1,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x26000000),
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.card),
          side: FolioBorders.side(Brightness.light),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FolioColors.lightPrimaryCta,
          foregroundColor: FolioColors.lightOnPrimaryCta,
          disabledBackgroundColor: FolioSurfaces.lightSurface2,
          disabledForegroundColor: FolioColors.lightTextMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
          ),
          textStyle: const TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FolioColors.lightTextPrimary,
          side: const BorderSide(
            color: FolioBorders.lightGlass,
            width: FolioBorders.hairline,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
          ),
          textStyle: const TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FolioColors.lightTextPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FolioRadius.pill),
          ),
          textStyle: const TextStyle(
            fontFamily: FolioTypography.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: FolioColors.lightTextPrimary,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: FolioSurfaces.lightSurface2,
        selectedColor: FolioColors.lightPrimaryCta,
        disabledColor: FolioSurfaces.lightSurface2,
        labelStyle: const TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: FolioColors.lightTextPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: FolioTypography.fontFamily,
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(
          color: FolioBorders.lightDefault,
          width: FolioBorders.hairline,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioRadius.pill),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FolioColors.lightPrimaryCta,
        linearTrackColor: FolioSurfaces.lightSurface2,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: FolioColors.lightPrimaryCta,
        selectionColor: FolioColors.lightPrimaryCta.withValues(alpha: 0.14),
        selectionHandleColor: FolioColors.lightPrimaryCta,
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
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: FolioBorders.side(Brightness.light),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: FolioBorders.side(Brightness.light),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: const BorderSide(
            color: FolioColors.lightPrimaryCta,
            width: 1.2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: const BorderSide(color: FolioColors.roseLight),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FolioRadius.tile),
          borderSide: const BorderSide(
            color: FolioColors.roseLight,
            width: 1.2,
          ),
        ),
        labelStyle: const TextStyle(color: FolioColors.lightTextSecondary),
        hintStyle: const TextStyle(color: FolioColors.lightTextMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF16161C),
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
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.4,
        height: 1.08,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineSmall: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: FolioTypography.trackingPx(24, -0.025),
      ),
      titleLarge: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: FolioTypography.trackingPx(18, -0.02),
      ),
      titleMedium: TextStyle(
        fontFamily: FolioTypography.fontFamily,
        color: primary,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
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
        letterSpacing: 0.05,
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

/// Convenience extension to pick stepped surfaces, glass chrome, hairline
/// borders, and semantic accents based on current brightness.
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
  Color get folioGlass =>
      isDark ? FolioSurfaces.darkGlass : FolioSurfaces.lightGlass;
  Color get folioDock =>
      isDark ? FolioSurfaces.darkDock : FolioSurfaces.lightDock;
  Color get folioBorder =>
      isDark ? FolioBorders.darkDefault : FolioBorders.lightDefault;
  Color get folioBorderFocused =>
      isDark ? FolioBorders.darkFocused : FolioBorders.lightFocused;
  Color get folioGlassBorder =>
      isDark ? FolioBorders.darkGlass : FolioBorders.lightGlass;
  Color get folioTextPrimary =>
      isDark ? FolioColors.darkTextPrimary : FolioColors.lightTextPrimary;
  Color get folioTextSecondary =>
      isDark ? FolioColors.darkTextSecondary : FolioColors.lightTextSecondary;
  Color get folioTextMuted =>
      isDark ? FolioColors.darkTextMuted : FolioColors.lightTextMuted;
  Color get folioPrimaryCta =>
      isDark ? FolioColors.darkPrimaryCta : FolioColors.lightPrimaryCta;
  Color get folioOnPrimaryCta =>
      isDark ? FolioColors.darkOnPrimaryCta : FolioColors.lightOnPrimaryCta;
  Color get folioAccent => FolioColors.vermilion;
  Color get folioChampagne =>
      isDark ? FolioColors.champagneGold : FolioColors.champagneGoldDeep;
  Color get folioSuccess =>
      isDark ? FolioColors.emerald : FolioColors.emeraldLight;
  Color get folioWarning => isDark ? FolioColors.amber : FolioColors.amberLight;
  Color get folioError => isDark ? FolioColors.rose : FolioColors.roseLight;
  List<BoxShadow>? get folioCardShadow =>
      FolioSurfaces.cardShadowOf(Theme.of(this).brightness);
}
