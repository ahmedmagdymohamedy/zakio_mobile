import 'dart:ui';

import 'package:zakio/app/app_theme.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';

/// The design box every scene is drawn in. `ZakioStage` fits it into its
/// space (whole, centred), so every number in a scene is in these units.
abstract final class ZakioSceneMetrics {
  static const double width = 360;
  static const double height = 300;
  static const double centerX = width / 2;

  /// How wide Zakio stands in every scene, so he keeps his size from one
  /// scene to the next.
  static const double mascotWidth = 120;

  /// How far a scene slides as it is swiped in or out (a little parallax).
  static const double parallax = 70;
}

/// One environment Zakio stands in — the unit every new place is built from
/// (`.ai/rules/zakio_mascot.md`, "Environments"). One scene per file under
/// `scenes/`, listed once in `ZakioScenes`.
///
/// Like a move, a scene is pure: it draws from the clock and stores nothing,
/// so it is a `const` value. It tells the stage where Zakio stands
/// ([mascotFeet]) and what he does when ([cues]); the stage owns the clock
/// and the one Zakio.
abstract class ZakioScene {
  const ZakioScene();

  /// Seconds before [cues] play again — or, for a scene that does not
  /// [repeats], how long its little story lasts. The drawing may run on the
  /// clock freely (see [ZakioSceneFrame.t] and [ZakioSceneFrame.cycleT]).
  double get cycle;

  /// False for a story that ends, like reaching the top of the steps: its
  /// cues play once, then the scene holds its last moment until it leaves
  /// the screen (coming back plays it again).
  bool get repeats => true;

  /// The moment that best sums the scene up — shown still when the phone
  /// asks for reduced motion.
  double get posterTime;

  /// What Zakio does, and when (seconds into each cycle).
  List<ZakioCue> get cues => const [];

  /// Where Zakio's feet are at [cycleT] seconds into the cycle (design
  /// units, as drawn left to right). Most scenes: one fixed spot.
  Offset mascotFeet(double cycleT);

  /// Drawn behind Zakio: the ground, the sky, the props he stands among.
  void paintBehind(ZakioSceneFrame f);

  /// Drawn in front of Zakio: bursts and things that pass before him.
  void paintFront(ZakioSceneFrame f) {}
}

/// "Play [move] at [at] seconds into the cycle." A move with a direction (a
/// hop, a point) gives its [mirrored] twin for right-to-left screens, where
/// the stage draws the scene mirrored.
class ZakioCue {
  const ZakioCue(this.at, this.move, [this.mirrored]);

  final double at;
  final ZakioMove move;
  final ZakioMove? mirrored;

  ZakioMove moveFor({required bool isMirrored}) => isMirrored ? (mirrored ?? move) : move;
}

/// What a scene may draw with for one frame. Reused every frame; the canvas
/// is already in design units (and mirrored for right-to-left).
class ZakioSceneFrame {
  late Canvas canvas;

  /// Seconds since the scene came on screen (even partly, mid-swipe) —
  /// keeps counting, for entrances and endless drifts.
  double t = 0;

  /// Seconds into the current cycle — for what repeats with the
  /// [ZakioScene.cues]. Runs only while the scene is the settled page, and
  /// stops at [ZakioScene.cycle] when the scene does not repeat.
  double cycleT = 0;

  /// 1 while the scene is shown; falls to 0 as it is swiped away. Every
  /// colour goes through [tint] so the scene fades as one.
  double opacity = 1;

  /// The theme's colours — ground, cards and clouds take the surfaces, so a
  /// scene fits the light and the dark background alike.
  late AppThemeColors colors;
  bool isDark = false;

  /// [color] at [alpha] (0…1) of its own alpha, faded with the scene.
  Color tint(Color color, [double alpha = 1]) => color.withValues(alpha: (color.a * alpha * opacity).clamp(0.0, 1.0));
}
