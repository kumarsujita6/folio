import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'folio_colors.dart';

abstract final class FolioTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: FolioColors.champagneGold,
      onPrimary: Color(0xFF14110B),
      secondary: FolioColors.accentIndigo,
      onSecondary: Colors.white,
      surface: FolioColors.darkSurface,
      onSurface: FolioColors.darkTextPrimary,
      error: FolioColors.crimson,
      onError: Colors.white,
      outline: FolioColors.darkBorder,
      surfaceContainerHighest: FolioColors.darkSurfaceElevated,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: FolioColors.darkScaffold,
      canvasColor: FolioColors.darkScaffold,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: FolioColors.darkScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: FolioColors.darkScaffold,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          color: FolioColors.darkTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: FolioColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: FolioColors.darkBorder, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: FolioColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: FolioColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FolioColors.darkSurfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: FolioColors.darkBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FolioColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FolioColors.darkSurfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FolioColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FolioColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: FolioColors.champagneGold, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FolioColors.crimson),
        ),
        labelStyle: const TextStyle(color: FolioColors.darkTextSecondary),
        hintStyle: const TextStyle(color: FolioColors.darkTextMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FolioColors.darkSurfaceElevated,
        contentTextStyle: const TextStyle(
          color: FolioColors.darkTextPrimary,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: FolioColors.darkBorder),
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
      surface: FolioColors.lightSurface,
      onSurface: FolioColors.lightTextPrimary,
      error: FolioColors.crimson,
      onError: Colors.white,
      outline: FolioColors.lightBorder,
      surfaceContainerHighest: FolioColors.lightSurfaceElevated,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: FolioColors.lightScaffold,
      canvasColor: FolioColors.lightScaffold,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: FolioColors.lightScaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: FolioColors.lightSurface,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          color: FolioColors.lightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: FolioColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: FolioColors.lightBorder, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: FolioColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: FolioColors.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FolioColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: FolioColors.lightBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FolioColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FolioColors.lightSurfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FolioColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FolioColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFF111318), width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FolioColors.crimson),
        ),
        labelStyle: const TextStyle(color: FolioColors.lightTextSecondary),
        hintStyle: const TextStyle(color: FolioColors.lightTextMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF16181F),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
        color: primary,
        fontSize: 36,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineSmall: TextStyle(
        color: primary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: TextStyle(
        color: primary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        color: primary,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(
        color: secondary,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: TextStyle(
        color: secondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      labelLarge: TextStyle(
        color: primary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      labelSmall: TextStyle(
        color: secondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

/// Convenience extension to pick colors based on current brightness.
extension FolioThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get folioScaffold =>
      isDark ? FolioColors.darkScaffold : FolioColors.lightScaffold;
  Color get folioSurface =>
      isDark ? FolioColors.darkSurface : FolioColors.lightSurface;
  Color get folioElevated => isDark
      ? FolioColors.darkSurfaceElevated
      : FolioColors.lightSurfaceElevated;
  Color get folioBorder =>
      isDark ? FolioColors.darkBorder : FolioColors.lightBorder;
  Color get folioTextPrimary =>
      isDark ? FolioColors.darkTextPrimary : FolioColors.lightTextPrimary;
  Color get folioTextSecondary =>
      isDark ? FolioColors.darkTextSecondary : FolioColors.lightTextSecondary;
  Color get folioTextMuted =>
      isDark ? FolioColors.darkTextMuted : FolioColors.lightTextMuted;
  Color get folioAccent =>
      isDark ? FolioColors.champagneGold : const Color(0xFF111318);
}
