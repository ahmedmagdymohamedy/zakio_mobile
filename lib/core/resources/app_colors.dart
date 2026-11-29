import 'dart:ui';

/// Every colour the app's UI uses. Zakio is **dark-only** — the full guide is
/// `.ai/rules/design_guidelines.md`. The mascot's own colours live in
/// `ZakioPalette`, next to the code that draws him.
abstract class AppColors {
  // ── Brand guideline (user_stories/branding_and_theme/attachments) ──
  /// The brand purple: the logo, the mascot's hood and the 3D lip under
  /// every primary button. Too dark for text or a button face on the dark
  /// background — use [primary] there.
  static const Color brandPurple = Color(0xFF601095);
  static const Color brandLavender = Color(0xFFE1C3FF);
  static const Color brandCream = Color(0xFFFFF9EF);
  static const Color brandCoral = Color(0xFFFD8070);
  static const Color brandGold = Color(0xFFF4CE45);
  static const Color brandBlue = Color(0xFF4698FC);

  // ── Dark surfaces, back to front ──
  static const Color background = Color(0xFF14172A);
  static const Color surface = Color(0xFF1E2238);
  static const Color surfaceRaised = Color(0xFF292E49);
  static const Color border = Color(0xFF383E5E);

  // ── Text and icons on the dark surfaces ──
  static const Color textPrimary = Color(0xFFF4F2FA);
  static const Color textSecondary = Color(0xFFA9A6C4);
  static const Color textMuted = Color(0xFF6E6B8F);

  // ── Actions ──
  /// The brand purple lifted so it reads on [background] and carries white text.
  static const Color primary = Color(0xFF9038D9);
  static const Color primaryLip = brandPurple;
  static const Color disabled = Color(0xFF30344F);
  static const Color disabledLip = Color(0xFF262A42);

  /// The default lip under any clickable surface that doesn't bring its own.
  static const Color lip = Color(0x66000000);

  // ── Feedback ──
  /// Correct / done. Not in the brand guideline (to confirm with the owner).
  static const Color success = Color(0xFF5BC236);
  static const Color error = brandCoral;
  static const Color reward = brandGold;
  static const Color info = brandBlue;

  // ── Overlays ──
  static const Color scrim = Color(0x99070812);
  static const Color transparent = Color(0x00000000);
}
