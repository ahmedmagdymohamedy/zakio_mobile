import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_kit.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_palette.dart';

typedef _C = ZakioCurves;

/// "Welcome!" — a happy little world: a soft island, clouds drifting by,
/// balloons in the brand's colours floating up and bobbing, twinkles here
/// and there. Zakio stands on the island and waves hello — only that (the
/// owner, 2026-12-05: no celebration here), again each cycle.
final class ZakioWelcomeScene extends ZakioScene {
  const ZakioWelcomeScene();

  static const Offset _feet = Offset(ZakioSceneMetrics.centerX, 262);

  @override
  double get cycle => 7;

  @override
  double get posterTime => 2.2;

  @override
  List<ZakioCue> get cues => const [ZakioCue(0.35, ZakioMoves.wave)];

  @override
  Offset mascotFeet(double cycleT) => _feet;

  /// The balloons: where each knot floats, its width, face and lip.
  static const List<Offset> _knots = [Offset(58, 178), Offset(98, 104), Offset(300, 148), Offset(326, 212)];
  static const List<double> _widths = [30, 22, 32, 22];
  static const List<Color> _faces = [ZakioScenePalette.coral, ZakioScenePalette.purple, ZakioScenePalette.blue, ZakioScenePalette.gold];
  static const List<Color> _lips = [ZakioScenePalette.coralLip, ZakioScenePalette.purpleLip, ZakioScenePalette.blueLip, ZakioScenePalette.goldLip];

  @override
  void paintBehind(ZakioSceneFrame f) {
    final canvas = f.canvas;
    final t = f.t;
    // A soft halo behind Zakio.
    ZakioFx.softLight(canvas, ZakioScenePalette.lavender, const Offset(ZakioSceneMetrics.centerX, 176), 150, 132, (f.isDark ? 0.16 : 0.5) * f.opacity);
    _paintClouds(f, t);
    // A little island of two soft mounds, whole inside the scene.
    ZakioSceneKit.oval(f, const Offset(98, 262), 84, 30, f.colors.border);
    ZakioSceneKit.oval(f, const Offset(192, 274), 164, 24, f.colors.surfaceRaised);
    _paintFlowers(f, t);
    for (var i = 0; i < _knots.length; i++) {
      _paintBalloon(f, i, t);
    }
  }

  /// Two clouds drift slowly back and forth.
  static void _paintClouds(ZakioSceneFrame f, double t) {
    final show = _C.smooth(_C.seg(t, 0, 0.6)) * f.opacity;
    ZakioFx.cloud(f.canvas, Offset(84 + 10 * math.sin(t * 0.35), 52), 66, f.colors.surface, f.colors.border, show);
    ZakioFx.cloud(f.canvas, Offset(282 - 8 * math.sin(t * 0.28 + 1), 70), 52, f.colors.surface, f.colors.border, show);
  }

  /// Little flowers dot the front hill.
  static void _paintFlowers(ZakioSceneFrame f, double t) {
    const spots = [Offset(62, 266), Offset(112, 284), Offset(258, 284), Offset(318, 272)];
    for (var i = 0; i < spots.length; i++) {
      final grow = _C.easeOutBack(_C.seg(t, 0.3 + 0.1 * i, 0.8 + 0.1 * i));
      final c = spots[i];
      final petal = i.isEven ? ZakioScenePalette.coral : ZakioScenePalette.lavenderLip;
      for (var k = 0; k < 5; k++) {
        final a = k * 2 * math.pi / 5 + 0.3 * math.sin(t + i);
        ZakioSceneKit.dot(f, c + Offset(math.cos(a), math.sin(a)) * 4.2 * grow, 3.2 * grow, petal);
      }
      ZakioSceneKit.dot(f, c, 2.6 * grow, ZakioScenePalette.gold);
    }
  }

  /// A balloon floats up into place, then bobs and sways.
  static void _paintBalloon(ZakioSceneFrame f, int i, double t) {
    final rise = _C.easeOutBack(_C.seg(t, 0.1 + 0.16 * i, 1.2 + 0.16 * i), 1.2);
    if (rise <= 0) return;
    final bob = 5 * math.sin(2 * math.pi * t / 3.2 + i * 1.7);
    final knot = _knots[i] + Offset(0, 150 * (1 - rise) + bob);
    final sway = 0.09 * math.sin(2 * math.pi * t / 4.1 + i * 2.3);
    ZakioSceneKit.balloon(f, knot, _widths[i], _faces[i], _lips[i], sway: sway, alpha: _C.clamp01(rise * 1.5));
  }

  @override
  void paintFront(ZakioSceneFrame f) {
    // Twinkles pop round him, one after another, forever.
    const spots = [Offset(126, 150), Offset(238, 118), Offset(40, 236), Offset(222, 210), Offset(150, 64), Offset(336, 104)];
    const period = 2.6;
    const life = 0.7;
    for (var i = 0; i < spots.length; i++) {
      final age = ((f.t - 0.6 - 0.43 * i) % period) / life;
      if (f.t < 0.6 + 0.43 * i || age >= 1) continue;
      final pop = _C.easeOutBack(_C.seg(age, 0, 0.35)) * (1 - _C.smooth(_C.seg(age, 0.55, 1)));
      _twinklePaint.color = f.tint(i.isEven ? ZakioScenePalette.gold : ZakioScenePalette.lavenderLip);
      ZakioFx.sparkle(_twinklePath, spots[i], (i.isEven ? 8 : 6) * pop, age * 1.5);
      f.canvas.drawPath(_twinklePath, _twinklePaint);
    }
  }

  static final Paint _twinklePaint = Paint();
  static final Path _twinklePath = Path();
}
