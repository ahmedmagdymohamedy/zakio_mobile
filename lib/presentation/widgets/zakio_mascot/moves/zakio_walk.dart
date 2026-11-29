import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';

typedef _C = ZakioCurves;

/// A happy little walk, looped until `ZakioController.stop`.
///
/// Zakio first turns [turnAngle] (60°) toward where he walks — the head a
/// beat ahead of the body — so he no longer looks at the camera; then
/// bouncy short steps: the body dips on every footfall and rises as the
/// legs pass, a waddle, arms swinging against the legs, the head bobbing a
/// beat late, and the antennae trailing it all. A puff of dust rises from
/// each heel. Stopping turns him back to face the child.
///
/// He walks in place; to cross the screen, move the widget [travelSpeed]
/// design units a second (scaled to the widget) and the planted foot stays
/// put on the floor.
final class ZakioWalk extends ZakioMove {
  /// [facing] +1 walks toward the viewer's right, −1 toward the left.
  const ZakioWalk(this.facing);

  final double facing;

  /// How far Zakio turns away from the camera to walk.
  static const double turnAngle = 60 * math.pi / 180;

  /// Seconds for two steps.
  static const double cycle = 0.84;

  static const double _legSwing = 0.6;
  static const double _footLift = 11;
  static const double _bob = 5.5;
  static const double _armSwing = 0.55;
  static const double _dustLife = 0.45;

  /// How fast a planted foot slides back, in design units a second.
  static double get travelSpeed => 4 * ZakioRig.legLength * math.sin(_legSwing) * math.sin(turnAngle) / cycle;

  @override
  double? get seconds => null;

  @override
  double get fxTail => _dustLife;

  @override
  void apply(ZakioMoveFrame f) {
    final w = f.weight;
    final e = _C.smooth(w);
    final b = f.body;
    final phase = 2 * math.pi * f.t / cycle;
    final stride = math.sin(phase);
    final lift = math.cos(phase);

    b
      ..turn += facing * turnAngle * e
      ..headTurn += facing * 0.3 * (_C.smooth(math.min(1, w * 1.8)) - e);

    b.legLeft
      ..swing += _legSwing * e * stride
      ..lift += _footLift * e * math.max(0, lift);
    b.legRight
      ..swing -= _legSwing * e * stride
      ..lift += _footLift * e * math.max(0, -lift);

    // Highest as the legs pass, lowest on each footfall, a squash just after it.
    final passing = 0.5 + 0.5 * math.cos(2 * phase);
    b
      ..offsetY -= _bob * e * passing
      ..squash += 0.045 * e * math.max(0, -math.cos(2 * phase - 0.35))
      ..lean += facing * 0.07 * e + 0.03 * e * stride
      ..headLift += 1.6 * e * math.cos(2 * phase - 0.9)
      ..headTilt += 0.03 * e * math.sin(phase - 0.5)
      ..antennaPerk += 0.2 * e;

    final armWobble = 0.15 * e * math.sin(phase - 0.6);
    b.armLeft
      ..swing -= _armSwing * e * stride
      ..raise += 0.08 * e
      ..bend += armWobble;
    b.armRight
      ..swing += _armSwing * e * stride
      ..raise += 0.08 * e
      ..bend -= armWobble;

    if (_footfall(f.previousT) != _footfall(f.t)) f.jiggle += 0.035 * e;

    f.face
      ..lookX = facing * 0.55
      ..lookY = 0.05
      ..smile = 0.95
      ..mouthOpen = 0.08
      ..happyEyes = 0.2
      ..blush = 1.15;
    f.faceWeight = e;
  }

  /// How many footfalls have happened by [t]: one at every quarter and
  /// three-quarter of the cycle (each foot at the front of its stride).
  static int _footfall(double t) => ((t / cycle - 0.25) * 2).floor();

  // ─────────────────────────── effects ───────────────────────────

  static final Paint _dust = Paint();

  @override
  void paintFront(ZakioFxFrame fx) {
    final latest = _footfall(fx.t);
    for (var k = math.max(0, latest - 1); k <= latest; k++) {
      final landed = cycle * (0.25 + 0.5 * k);
      final age = (fx.t - landed) / _dustLife;
      if (age < 0 || age >= 1) continue;
      // Even footfalls are the left foot's, odd ones the right's.
      _paintPuff(fx.canvas, k.isEven ? fx.footLeft : fx.footRight, age, _C.smooth(fx.weight), k);
    }
  }

  /// Three soft round puffs behind the heel, rising, swelling and fading —
  /// in front of the figure, so the far foot's puff isn't lost behind the legs.
  void _paintPuff(Canvas canvas, Offset foot, double age, double strength, int seed) {
    if (strength < 0.2) return;
    final fade = (1 - age) * (1 - age);
    for (var i = 0; i < 3; i++) {
      final jitter = ZakioFx.hash(seed * 3 + i, 11);
      final x = -facing * (13 + 7 * i + 16 * age) + (jitter - 0.5) * 4;
      final y = -2 - 9 * age * (0.6 + jitter) - i * 1.5;
      final radius = (3.4 + 1.1 * i) * (0.8 + 1.4 * age);
      _dust.color = ZakioPalette.dust.withValues(alpha: 0.6 * fade * strength);
      canvas.drawCircle(foot + Offset(x, y), radius, _dust);
    }
  }
}
