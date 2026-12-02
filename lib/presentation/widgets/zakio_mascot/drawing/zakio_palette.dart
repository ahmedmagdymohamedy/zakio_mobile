import 'dart:ui';

/// Zakio's colours, taken from the brand's `full color character.svg` (the
/// class each one comes from is noted). Only the mascot code uses them; the
/// UI's colours are `AppColors`. Never recolour Zakio outside this file.
abstract final class ZakioPalette {
  /// Head, body and limbs (.cls-3) — the brand purple.
  static const Color hood = Color(0xFF601095);

  /// The light rim on top of the head and the antenna balls (.cls-2).
  static const Color hoodLight = Color(0xFF7533A8);

  /// The face rim, arm creases, cast shadows and lashes (.cls-16).
  static const Color hoodShade = Color(0xFF4C1083);

  /// The antenna stalks' dark and light edges (.cls-6, .cls-15).
  static const Color stalkShade = Color(0xFF452670);
  static const Color stalkLight = Color(0xFFAF89CE);

  /// A small sheen on the antenna balls (not in the logo: they read as
  /// round on the dark background).
  static const Color ballSheen = Color(0xFF9C66CC);

  /// The face and the chest badge (.cls-4), and the hood's shadow on the
  /// top of the face (.cls-12).
  static const Color face = Color(0xFFFFFFFF);
  static const Color faceShade = Color(0xFFEDDEFC);

  /// Eyes: socket ring (.cls-11), iris (.cls-14, also the Z), pupil (.cls-5)
  /// and glint (.cls-1).
  static const Color eyeRing = Color(0xFFF4F4F4);
  static const Color iris = Color(0xFF675FC4);
  static const Color pupil = Color(0xFF3A2B6C);
  static const Color glint = Color(0xFFFCFDF7);

  /// Cheeks (.cls-9).
  static const Color blush = Color(0xFFE9DCF7);

  /// Sadness (not in the logo): eyes welling up, a tear and its shine.
  static const Color teary = Color(0xFFA9D8F5);
  static const Color tear = Color(0xFF7CC4EE);
  static const Color tearShine = Color(0xFFE6F5FF);

  /// The smile is drawn in the hood colour; an open mouth shows these.
  static const Color mouth = hood;
  static const Color mouthInside = Color(0xFF3B0A5E);
  static const Color tongue = Color(0xFFF590B6);

  /// The default floor shadow and soft back-light (the brand lavender at
  /// 10 %) — on screen the widget uses the theme's, so Zakio fits the light
  /// and the dark background alike.
  static const Color glow = Color(0x1AE1C3FF);
  static const Color floorShadow = Color(0x66000000);

  /// Effects: twinkles (the brand gold and lavender), motion marks, dust,
  /// confetti in the brand's colours, the sad cloud and its rain.
  static const Color sparkle = Color(0xFFF4CE45);
  static const Color sparkleSoft = Color(0xFFE1C3FF);
  static const Color sparkleWhite = Color(0xFFFFFFFF);
  static const Color dust = Color(0xFFE4D8F7);
  static const List<Color> confetti = [Color(0xFF9038D9), Color(0xFF4698FC), Color(0xFFF4CE45), Color(0xFFFD8070), Color(0xFFE1C3FF)];
  static const Color cloud = Color(0xFFB6BBC8);
  static const Color cloudShade = Color(0xFF959BAA);
  static const Color rain = Color(0xFF8FC6EE);
}
