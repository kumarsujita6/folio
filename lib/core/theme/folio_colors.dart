import 'package:material_ui/material_ui.dart';

import 'folio_tokens.dart';

export 'folio_tokens.dart';

/// Semantic color tokens shared across AMOLED dark mode and crisp light mode.
/// Kept intentionally restrained: warm muted gold for primary CTAs/focus,
/// emerald for Paid/Liquid/Reconciled, amber for Warnings/Unbilled/Fees,
/// and muted rose for Shortfalls/Errors/Destructive actions.
abstract final class FolioColors {
  // Pitch-Black AMOLED Dark surfaces (delegating to FolioSurfaces / FolioBorders)
  static const Color darkScaffold = FolioSurfaces.darkScaffold;
  static const Color darkSurface = FolioSurfaces.darkSurface1;
  static const Color darkSurfaceElevated = FolioSurfaces.darkSurface2;
  static const Color darkSurfaceHighest = FolioSurfaces.darkSurface3;
  static const Color darkBorder = FolioBorders.darkDefault;
  static const Color darkBorderFocused = FolioBorders.darkFocused;
  static const Color darkTextPrimary = Color(0xFFF5F6FA);
  static const Color darkTextSecondary = Color(0xFFA1A5B3);
  static const Color darkTextMuted = Color(0xFF858A9B);

  // Crisp Minimalist Light surfaces
  static const Color lightScaffold = FolioSurfaces.lightScaffold;
  static const Color lightSurface = FolioSurfaces.lightSurface1;
  static const Color lightSurfaceElevated = FolioSurfaces.lightSurface2;
  static const Color lightSurfaceHighest = FolioSurfaces.lightSurface3;
  static const Color lightBorder = FolioBorders.lightDefault;
  static const Color lightBorderFocused = FolioBorders.lightFocused;
  static const Color lightTextPrimary = Color(0xFF0D0F14);
  static const Color lightTextSecondary = Color(0xFF4E5565);
  static const Color lightTextMuted = Color(0xFF636A7B);

  // Disciplined semantic accents
  static const Color champagneGold = Color(0xFFD9B878);
  static const Color silverAccent = Color(0xFFD7DCE6);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldLight = Color(0xFF0B875B);
  static const Color emeraldSoft = Color(0xFF064E3B);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberLight = Color(0xFFB45309);
  static const Color amberSoft = Color(0xFF78350F);

  /// Muted rose for shortfalls, errors, and destructive states.
  static const Color rose = Color(0xFFE56B75);
  static const Color roseLight = Color(0xFFC84B59);
  static const Color crimson = rose;
  static const Color crimsonSoft = Color(0xFF7F1D1D);
  static const Color accentIndigo = Color(0xFF7C8CF8);
}
