import 'package:material_ui/material_ui.dart';

import 'folio_tokens.dart';

export 'folio_tokens.dart';

/// Shared action, surface and status colors for both themes.
abstract final class FolioColors {
  static const Color vermilion = Color(0xFFFF5A1F);
  // Pitch-Black AMOLED Dark surfaces
  static const Color darkScaffold = FolioSurfaces.darkScaffold;
  static const Color darkSurface = FolioSurfaces.darkSurface1;
  static const Color darkSurfaceElevated = FolioSurfaces.darkSurface2;
  static const Color darkSurfaceHighest = FolioSurfaces.darkSurface3;
  static const Color darkBorder = FolioBorders.darkDefault;
  static const Color darkBorderFocused = FolioBorders.darkFocused;
  static const Color darkTextPrimary = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xA6FFFFFF);
  static const Color darkTextMuted = Color(0xFFAAAAAF);
  static const Color darkPrimaryCta = vermilion;
  static const Color darkOnPrimaryCta = Color(0xFF09090B);

  // Porcelain & Ink Light surfaces
  static const Color lightScaffold = FolioSurfaces.lightScaffold;
  static const Color lightSurface = FolioSurfaces.lightSurface1;
  static const Color lightSurfaceElevated = FolioSurfaces.lightSurface2;
  static const Color lightSurfaceHighest = FolioSurfaces.lightSurface3;
  static const Color lightBorder = FolioBorders.lightDefault;
  static const Color lightBorderFocused = FolioBorders.lightFocused;
  static const Color lightTextPrimary = Color(0xFF111116);
  static const Color lightTextSecondary = Color(0xFF4F5360);
  static const Color lightTextMuted = Color(0xFF575C69);
  static const Color lightPrimaryCta = vermilion;
  static const Color lightOnPrimaryCta = darkOnPrimaryCta;

  // Signature & semantic accents (refined, muted, disciplined)
  static const Color champagneGold = vermilion;
  static const Color champagneGoldDeep = Color(0xFFAA3200);
  static const Color silverAccent = Color(0xFFD4D4DD);

  static const Color emerald = Color(0xFF22C55E);
  static const Color emeraldLight = Color(0xFF16A34A);
  static const Color emeraldSoft = Color(0xFF064E3B);

  static const Color amber = vermilion;
  static const Color amberLight = champagneGoldDeep;
  static const Color amberSoft = Color(0xFF78350F);

  /// Refined coral rose for shortfalls, overdue alerts, and destructive actions.
  static const Color rose = Color(0xFFFB7185);
  static const Color roseLight = Color(0xFFE11D48);
  static const Color crimson = rose;
  static const Color crimsonSoft = Color(0xFF7F1D1D);
}
