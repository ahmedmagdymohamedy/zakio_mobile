import 'dart:ui';

/// The raw colour values. **Only `lib/app/app_theme.dart` reads them** — it
/// maps them onto the light and dark themes. Widgets and screens never use
/// this class: they read the theme (`Theme.of(context)`, `context.appColors`),
/// so the whole look changes from one place (`.ai/rules/design_guidelines.md`).
/// The mascot's own colours live in `ZakioPalette`.
abstract class AppColors {
  // ── Brand guideline (user_stories/branding_and_theme/attachments) ──
  /// The brand purple: the logo, the mascot's hood and the 3D lip under
  /// every primary button.
  static const Color brandPurple = Color(0xFF601095);
  static const Color brandLavender = Color(0xFFE1C3FF);
  static const Color brandCream = Color(0xFFFFF9EF);
  static const Color brandCoral = Color(0xFFFD8070);
  static const Color brandGold = Color(0xFFF4CE45);
  static const Color brandBlue = Color(0xFF4698FC);

  // ── Both themes ──
  /// The main action's face: the brand purple lifted so it carries white
  /// text and reads on both the cream and the night background.
  static const Color primary = Color(0xFF9038D9);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);

  // ── Light theme (the default): the brand cream, white cards ──
  static const Color lightBackground = brandCream;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceRaised = Color(0xFFF4ECDF);
  static const Color lightBorder = Color(0xFFE8DECE);
  static const Color lightTextPrimary = Color(0xFF2B1740);
  static const Color lightTextSecondary = Color(0xFF6B6080);
  static const Color lightTextMuted = Color(0xFF8E879C);
  static const Color lightDisabled = Color(0xFFECE5DA);
  static const Color lightDisabledLip = Color(0xFFDCD3C5);
  static const Color lightOnDisabled = Color(0xFFA79FB0);
  static const Color lightLip = Color(0xFFE3D8C6);
  // Feedback deepened from the brand colours so they read as text on cream.
  static const Color lightSuccess = Color(0xFF2A7F1B);
  static const Color lightError = Color(0xFFC93E31);
  static const Color lightInfo = Color(0xFF2A6FC4);
  static const Color lightScrim = Color(0x66251836);
  static const Color lightMascotShadow = Color(0x33601095);

  // ── Dark theme (when the phone is in dark mode) ──
  static const Color darkBackground = Color(0xFF14172A);
  static const Color darkSurface = Color(0xFF1E2238);
  static const Color darkSurfaceRaised = Color(0xFF292E49);
  static const Color darkBorder = Color(0xFF383E5E);
  static const Color darkTextPrimary = Color(0xFFF4F2FA);
  static const Color darkTextSecondary = Color(0xFFA9A6C4);
  static const Color darkTextMuted = Color(0xFF6E6B8F);
  static const Color darkDisabled = Color(0xFF30344F);
  static const Color darkDisabledLip = Color(0xFF262A42);
  static const Color darkLip = Color(0x66000000);
  static const Color darkSuccess = Color(0xFF5BC236);
  static const Color darkScrim = Color(0x99070812);
  static const Color darkMascotShadow = Color(0x66000000);

  /// The mascot's soft back-light on the dark background (10 % lavender).
  static const Color darkMascotGlow = Color(0x1AE1C3FF);
}
