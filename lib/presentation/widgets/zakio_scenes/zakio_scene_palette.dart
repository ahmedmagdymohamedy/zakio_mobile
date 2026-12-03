import 'dart:ui';

/// The colours of the props in Zakio's scenes — the brand's colours, each
/// with its lip (one hard-edged darker shade, never grey or black), the same
/// on the light and the dark background. Neutral things (the ground, cards,
/// clouds, strings) take the theme's surfaces through `ZakioSceneFrame.colors`
/// instead. Only scene code uses this file.
abstract final class ZakioScenePalette {
  /// The main action's purple, on the brand purple.
  static const Color purple = Color(0xFF9038D9);
  static const Color purpleLip = Color(0xFF601095);

  static const Color blue = Color(0xFF4698FC);
  static const Color blueLip = Color(0xFF2E6FCC);

  /// The brand gold: stars and rewards.
  static const Color gold = Color(0xFFF4CE45);
  static const Color goldLip = Color(0xFFD3A51F);

  static const Color coral = Color(0xFFFD8070);
  static const Color coralLip = Color(0xFFDB5B4B);

  static const Color lavender = Color(0xFFE1C3FF);
  static const Color lavenderLip = Color(0xFFC09AEB);

  /// A small shine on round props (balloons, the star).
  static const Color shine = Color(0xFFFFFFFF);
}
