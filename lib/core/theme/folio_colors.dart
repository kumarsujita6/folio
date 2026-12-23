import 'package:material_ui/material_ui.dart';

import 'folio_tokens.dart';

export 'folio_tokens.dart';

/// Semantic color tokens for Obsidian & Liquid Titanium (Dark) and
/// Porcelain & Ink (Light). Zero stray Material purple/indigo accents.
abstract final class FolioColors {
  // Pitch-Black AMOLED Dark surfaces
  static const Color darkScaffold = FolioSurfaces.darkScaffold;
  static const Color darkSurface = FolioSurfaces.darkSurface1;
  static const Color darkSurfaceElevated = FolioSurfaces.darkSurface2;
  static const Color darkSurfaceHighest = FolioSurfaces.darkSurface3;
  static const Color darkBorder = FolioBorders.darkDefault;
  static const Color darkBorderFocused = FolioBorders.darkFocused;
  static const Color darkTextPrimary = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xFFA0A0AB);
  static const Color darkTextMuted = Color(0xFF838390);
  static const Color darkPrimaryCta = Color(0xFFF5F5F7);
  static const Color darkOnPrimaryCta = Color(0xFF09090B);

  // Porcelain & Ink Light surfaces
  static const Color lightScaffold = FolioSurfaces.lightScaffold;
  static const Color lightSurface = FolioSurfaces.lightSurface1;
  static const Color lightSurfaceElevated = FolioSurfaces.lightSurface2;
  static const Color lightSurfaceHighest = FolioSurfaces.lightSurface3;
  static const Color lightBorder = FolioBorders.lightDefault;
  static const Color lightBorderFocused = FolioBorders.lightFocused;
  static const Color lightTextPrimary = Color(0xFF111115);
  static const Color lightTextSecondary = Color(0xFF4F5360);
  static const Color lightTextMuted = Color(0xFF6B7080);
  static const Color lightPrimaryCta = Color(0xFF111115);
  static const Color lightOnPrimaryCta = Color(0xFFFFFFFF);

  // Signature & semantic accents (refined, muted, disciplined)
  static const Color champagneGold = Color(0xFFE8C97A);
  static const Color champagneGoldDeep = Color(0xFF9C7A2C);
  static const Color silverAccent = Color(0xFFD7DCE6);

  static const Color emerald = Color(0xFF34D399);
  static const Color emeraldLight = Color(0xFF059669);
  static const Color emeraldSoft = Color(0xFF064E3B);

  static const Color amber = Color(0xFFFBBF24);
  static const Color amberLight = Color(0xFFB45309);
  static const Color amberSoft = Color(0xFF78350F);

  /// Refined coral rose for shortfalls, overdue alerts, and destructive actions.
  static const Color rose = Color(0xFFFB7185);
  static const Color roseLight = Color(0xFFE11D48);
  static const Color crimson = rose;
  static const Color crimsonSoft = Color(0xFF7F1D1D);
}
