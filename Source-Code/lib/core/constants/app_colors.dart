import 'package:material_ui/material_ui.dart';

/// Blue, purple, and white senior-friendly palette for Sleep Pilot.
class AppColors {
  AppColors._();

  // Brand Primary (Deep calming indigo-blue)
  static const Color primaryBlue = Color(0xFF2B59C3);
  static const Color darkBlue = Color(0xFF1A2A6C);
  static const Color skyBlue = Color(0xFF5B8DEF);
  static const Color softBlue = Color(0xFFEBF2FF);

  // Brand Secondary (Restful lavender-purple)
  static const Color primaryPurple = Color(0xFF6B4EFF);
  static const Color deepPurple = Color(0xFF432C9E);
  static const Color softPurple = Color(0xFFF2EEFF);
  static const Color moonGold = Color(0xFFFFD166);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF6F7FC);
  static const Color surfaceTint = Color(0xFFEEF0FA);
  static const Color textPrimary = Color(0xFF141B34);
  static const Color textSecondary = Color(0xFF4F5977);
  static const Color border = Color(0xFFDCE1F0);

  // Semantic
  static const Color success = Color(0xFF1F9D68);
  static const Color successSoft = Color(0xFFE7F7F0);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3E2);
  static const Color danger = Color(0xFFD63B4D);
  static const Color dangerSoft = Color(0xFFFDECEF);

  // High Contrast
  static const Color hcBackground = Color(0xFF0A0E1A);
  static const Color hcSurface = Color(0xFF161D33);
  static const Color hcPrimary = Color(0xFFFFE066);
  static const Color hcSecondary = Color(0xFF8FB8FF);
  static const Color hcText = Color(0xFFFFFFFF);
  static const Color hcBorder = Color(0xFFFFE066);

  static const LinearGradient nightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF18245B), Color(0xFF3E2A8A), Color(0xFF5D3FD3)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, primaryPurple],
  );
}
