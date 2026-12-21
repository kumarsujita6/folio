import 'package:material_ui/material_ui.dart';

/// Semantic color tokens shared across AMOLED dark mode and crisp light mode.
abstract final class FolioColors {
  // Pitch-Black AMOLED Dark surfaces
  static const Color darkScaffold = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF0E0E12);
  static const Color darkSurfaceElevated = Color(0xFF16161D);
  static const Color darkBorder = Color(0xFF23232E);
  static const Color darkTextPrimary = Color(0xFFF5F6FA);
  static const Color darkTextSecondary = Color(0xFF9699A6);
  static const Color darkTextMuted = Color(0xFF606370);

  // Crisp Minimalist Light surfaces
  static const Color lightScaffold = Color(0xFFF6F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF0F2F6);
  static const Color lightBorder = Color(0xFFE2E6EE);
  static const Color lightTextPrimary = Color(0xFF0D0F14);
  static const Color lightTextSecondary = Color(0xFF565D6D);
  static const Color lightTextMuted = Color(0xFF8B92A2);

  // Luxury metallic accent & status colors
  static const Color champagneGold = Color(0xFFD9B878);
  static const Color silverAccent = Color(0xFFD7DCE6);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldSoft = Color(0xFF064E3B);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFF78350F);
  static const Color crimson = Color(0xFFEF4444);
  static const Color crimsonSoft = Color(0xFF7F1D1D);
  static const Color accentIndigo = Color(0xFF7C8CF8);
}
