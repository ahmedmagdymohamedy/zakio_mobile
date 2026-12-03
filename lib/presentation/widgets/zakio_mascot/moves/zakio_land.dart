import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Ta-da!" — Zakio drops in from above and lands: arms up and eyes wide as
/// he falls, a big squash with happy squeezed eyes on touch-down, a puff of
/// dust and a ring of gold twinkles, a little rebound into a ta-da pose,
/// then rest.
///
/// The fall itself is the screen's: move the widget down from above over
/// [fallSeconds] (accelerating, like gravity) while this plays — the move
/// keeps him in place and lands exactly when the widget arrives.
final class ZakioLand extends ZakioMove {
  const ZakioLand();

  /// Seconds from the start of the move to touch-down.
  static const double fallSeconds = 0.42;

  static const double _seconds = 1.5;

  @override
  double? get seconds => _seconds;

  @override
  double get fxTail => 0.2;

  static const double _touch = fallSeconds / _seconds;
  static const double _reboundEnd = 0.62;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final falling = _C.smooth(_C.seg(p, 0, 0.12)) * (1 - _C.seg(p, _touch, _touch + 0.04));
    final impact = _C.bump(p, _touch, _touch + 0.2);
    final rebound = _C.hop(p, _touch + 0.12, _reboundEnd);
    final taDa = _C.easeOutBack(_C.seg(p, _touch + 0.1, _touch + 0.24)) * (1 - _C.smooth(_C.seg(p, 0.72, 0.96)));
    final e = _C.envelope(p, 0.06, 0.85);

    ZakioMoveKit.faceTheChild(f, e);
    ZakioMoveKit.pauseLoop(f, e);
    b
      ..offsetY -= 12 * rebound
      ..squash += -0.07 * falling + 0.24 * impact + 0.06 * _C.bump(p, _reboundEnd, _reboundEnd + 0.1)
      ..antennaPerk += 1.3 * falling - 0.5 * impact + 0.8 * taDa;
    if (f.crossed(fallSeconds)) f.jiggle += 0.14;
    if (f.crossed(_reboundEnd * _seconds)) f.jiggle += 0.05;

    _armUp(b.armLeft, falling, impact, taDa);
    _armUp(b.armRight, falling, impact, taDa);
    // Feet dangle while falling, then plant a little apart.
    final dangle = 0.15 * falling * _C.wave(f.t, 3.2);
    b.legLeft
      ..swing += dangle
      ..spread += 0.12 * impact;
    b.legRight
      ..swing -= dangle
      ..spread += 0.12 * impact;

    final squeeze = _C.smooth(_C.seg(p, _touch - 0.02, _touch + 0.04)) * (1 - _C.smooth(_C.seg(p, _touch + 0.14, _touch + 0.22)));
    f.face
      ..eyeScale = 1 + 0.12 * falling
      ..pupilScale = 1 - 0.15 * falling
      ..lookY = 0.35 - 0.6 * falling
      ..closeLeft = squeeze
      ..closeRight = squeeze
      ..closedStyle = ZakioClosedEye.happy
      ..happyEyes = 0.7 * taDa
      ..browRaise = falling
      ..brow = 0.6 * falling
      ..smile = 0.4 + 0.6 * _C.smooth(_C.seg(p, _touch, _touch + 0.1))
      ..mouthOpen = 0.5 * falling + 0.55 * taDa
      ..blush = 1.5;
    f.faceWeight = e;
  }

  static void _armUp(ZakioArmPose arm, double falling, double impact, double taDa) {
    arm
      ..raise += 1.05 * falling - 0.2 * impact + 1.25 * taDa
      ..reach += 0.15 * taDa
      ..bend -= 0.35 * falling + 0.2 * taDa;
  }

  // ─────────────────────────── effects ───────────────────────────

  static const double _dustLife = 0.55;
  static const double _twinkleLife = 0.6;
  static final Paint _paint = Paint();
  static final Path _path = Path();

  @override
  void paintBehind(ZakioFxFrame fx) {
    final age = (fx.t - fallSeconds) / _dustLife;
    if (age <= 0 || age >= 1) return;
    final fade = (1 - age) * (1 - age);
    // Puffs roll out to both sides of the feet along the floor.
    for (var i = 0; i < 4; i++) {
      final side = i.isEven ? -1.0 : 1.0;
      final foot = side < 0 ? fx.footLeft : fx.footRight;
      final k = i ~/ 2;
      final x = side * (10 + 22 * _C.easeOutCubic(age) + 10 * k);
      final y = -3 - 8 * age * (0.6 + 0.5 * k);
      _paint.color = ZakioPalette.dust.withValues(alpha: 0.75 * fade);
      fx.canvas.drawCircle(foot + Offset(x, y), (4.5 - k) * (0.8 + 1.2 * age), _paint);
    }
  }

  @override
  void paintFront(ZakioFxFrame fx) {
    final age = (fx.t - fallSeconds - 0.04) / _twinkleLife;
    if (age <= 0 || age >= 1) return;
    final center = (fx.footLeft + fx.footRight) / 2 + const Offset(0, -60);
    for (var i = 0; i < 6; i++) {
      final angle = math.pi + math.pi * (i + 0.5) / 6;
      final distance = 70 + 30 * _C.easeOutCubic(age) + 8 * ZakioFx.hash(i, 4);
      final c = center + Offset(math.cos(angle) * distance, math.sin(angle) * distance * 0.75);
      final pop = _C.easeOutBack(_C.seg(age, 0, 0.3)) * (1 - _C.smooth(_C.seg(age, 0.5, 1)));
      _paint.color = i.isEven ? ZakioPalette.sparkle : ZakioPalette.hoodLight;
      ZakioFx.sparkle(_path, c, (i.isEven ? 8 : 5.5) * pop, age * 2);
      fx.canvas.drawPath(_path, _paint);
    }
  }
}
