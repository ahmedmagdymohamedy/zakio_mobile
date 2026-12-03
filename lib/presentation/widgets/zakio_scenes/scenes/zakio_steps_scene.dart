import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_kit.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_palette.dart';

typedef _C = ZakioCurves;

/// "Step by step" — three chunky steps rise in the reading direction. Zakio hops up one step at a time; each step's
/// star lights up as he lands, he celebrates on the top one, then bounces
/// back down to start again. Level-up chevrons float up beside the top.
final class ZakioStepsScene extends ZakioScene {
  const ZakioStepsScene();

  static const List<double> _stepX = [82, 182, 282];
  static const List<double> _stepTop = [246, 208, 170];
  static const double _stepWidth = 88;
  static const double _stepBottom = 286;

  /// The cycle, in seconds: hop up at [_hopUp1] and [_hopUp2], celebrate on
  /// top, hop back down at [_hopDown].
  static const double _hopUp1 = 0.8;
  static const double _hopUp2 = 2.2;
  static const double _celebrateAt = 3.1;
  static const double _hopDown = 6;
  static const double _hop = ZakioHop.duration;

  /// When the feet touch down after a hop that starts at [start].
  static double _landing(double start) => start + ZakioHop.airEnd * _hop;

  @override
  double get cycle => 7.4;

  @override
  double get posterTime => 4.2;

  @override
  List<ZakioCue> get cues => const [
    ZakioCue(_hopUp1, ZakioMoves.hopRight, ZakioMoves.hopLeft),
    ZakioCue(_hopUp2, ZakioMoves.hopRight, ZakioMoves.hopLeft),
    ZakioCue(_celebrateAt, ZakioMoves.celebrate),
    ZakioCue(_hopDown, ZakioMoves.hopLeft, ZakioMoves.hopRight),
  ];

  static Offset _onStep(int i) => Offset(_stepX[i], _stepTop[i]);

  @override
  Offset mascotFeet(double cycleT) {
    final c = cycleT;
    if (c < _hopUp1) return _onStep(0);
    if (c < _hopUp1 + _hop) return _between(0, 1, c - _hopUp1, 22);
    if (c < _hopUp2) return _onStep(1);
    if (c < _hopUp2 + _hop) return _between(1, 2, c - _hopUp2, 22);
    if (c < _hopDown) return _onStep(2);
    if (c < _hopDown + _hop) return _between(2, 0, c - _hopDown, 30);
    return _onStep(0);
  }

  /// Partway through a hop from step [from] to [to], [s] seconds in: he
  /// travels only while in the air, on an extra arc of [lift] so he clears
  /// the step's edge (the hop's own arc is small at this size).
  static Offset _between(int from, int to, double s, double lift) {
    final p = s / _hop;
    final travel = _C.smooth(_C.seg(p, ZakioHop.airStart, ZakioHop.airEnd));
    final arc = _C.hop(p, ZakioHop.airStart, ZakioHop.airEnd);
    return Offset.lerp(_onStep(from), _onStep(to), travel)! - Offset(0, lift * arc);
  }

  static const List<Color> _faces = [ZakioScenePalette.blue, ZakioScenePalette.purple, ZakioScenePalette.gold];
  static const List<Color> _lips = [ZakioScenePalette.blueLip, ZakioScenePalette.purpleLip, ZakioScenePalette.goldLip];

  @override
  void paintBehind(ZakioSceneFrame f) {
    final c = f.cycleT;
    ZakioSceneKit.floor(f, const Offset(ZakioSceneMetrics.centerX, _stepBottom + 8), 172, 11);
    _paintChevrons(f);
    for (var i = 0; i < _stepX.length; i++) {
      final rect = Rect.fromLTRB(_stepX[i] - _stepWidth / 2, _stepTop[i], _stepX[i] + _stepWidth / 2, _stepBottom);
      ZakioSceneKit.block(f, rect, 14, _faces[i], _lips[i], depth: 7);
      _paintStar(f, i, c);
    }
  }

  /// How lit step [i]'s star is: the first always, the others from the
  /// moment he lands on them until he hops back down.
  static double _lit(int i, double c) {
    if (i == 0) return 1;
    final landed = _landing(i == 1 ? _hopUp1 : _hopUp2);
    return _C.easeOutBack(_C.seg(c, landed, landed + 0.3), 2.4) * (1 - _C.smooth(_C.seg(c, _hopDown, _hopDown + 0.4)));
  }

  static void _paintStar(ZakioSceneFrame f, int i, double c) {
    final center = Offset(_stepX[i], (_stepTop[i] + _stepBottom) / 2 + 2);
    final lit = _lit(i, c);
    ZakioSceneKit.star(f, center, 14, _lips[i], alpha: 0.85);
    ZakioSceneKit.star(f, center, 14 * lit, ZakioScenePalette.shine, rotation: 0.4 * (1 - _C.clamp01(lit)));
  }

  /// Level-up chevrons rise and fade beside the top step.
  static void _paintChevrons(ZakioSceneFrame f) {
    const period = 2.1;
    for (var i = 0; i < 3; i++) {
      final age = ((f.t + i * period / 3) % period) / period;
      final y = 150 - 70 * age;
      final alpha = _C.bump(age, 0, 1);
      const x = 336.0;
      ZakioSceneKit.line(f, Offset(x - 11, y + 8), Offset(x, y), ZakioScenePalette.lavenderLip, 5, alpha: alpha);
      ZakioSceneKit.line(f, Offset(x, y), Offset(x + 11, y + 8), ZakioScenePalette.lavenderLip, 5, alpha: alpha);
    }
  }

  @override
  void paintFront(ZakioSceneFrame f) {
    final c = f.cycleT;
    _paintLanding(f, 1, c - _landing(_hopUp1));
    _paintLanding(f, 2, c - _landing(_hopUp2));
  }

  /// A ring of twinkles bursts from a star as it lights.
  static void _paintLanding(ZakioSceneFrame f, int i, double age) {
    const life = 0.6;
    if (age <= 0 || age >= life) return;
    final k = age / life;
    final center = Offset(_stepX[i], (_stepTop[i] + _stepBottom) / 2 + 2);
    for (var j = 0; j < 6; j++) {
      final a = j * math.pi / 3 + 0.5;
      final at = center + Offset(math.cos(a), math.sin(a)) * (18 + 22 * _C.easeOutCubic(k));
      final pop = _C.easeOutBack(_C.seg(k, 0, 0.3)) * (1 - _C.smooth(_C.seg(k, 0.5, 1)));
      _paint.color = f.tint(j.isEven ? ZakioScenePalette.gold : ZakioScenePalette.shine);
      ZakioFx.sparkle(_path, at, 7 * pop, k * 2);
      f.canvas.drawPath(_path, _paint);
    }
  }

  static final Paint _paint = Paint();
  static final Path _path = Path();
}
