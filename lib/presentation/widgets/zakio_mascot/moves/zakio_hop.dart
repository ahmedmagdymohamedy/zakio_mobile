import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Boing!" — one bouncy hop toward [facing]: a crouch, a stretch on
/// take-off, a tuck in the air with the arms up and a half turn toward where
/// he hops, a squash on landing and a puff of dust.
///
/// He hops in place; to land somewhere else (the next step of a staircase),
/// move the widget there over [seconds] while this plays — the arc of the
/// jump is the move's, the travel is the screen's. [airStart] / [airEnd]
/// are the progress window he is off the ground.
final class ZakioHop extends ZakioMove {
  /// [facing] +1 hops toward the viewer's right, −1 toward the left.
  const ZakioHop(this.facing);

  final double facing;

  /// Length of one hop, in seconds.
  static const double duration = 0.8;

  /// Progress (0…1) when the feet leave and touch the ground.
  static const double airStart = 0.22;
  static const double airEnd = 0.74;

  /// How high the hop goes, in design units.
  static const double height = 40;

  @override
  double? get seconds => duration;

  @override
  double get fxTail => 0.3;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final crouch = _C.bump(p, 0, airStart + 0.04);
    final air = _C.hop(p, airStart, airEnd);
    final airborne = _C.smooth(_C.seg(p, airStart - 0.04, airStart + 0.08)) * (1 - _C.smooth(_C.seg(p, airEnd - 0.08, airEnd + 0.02)));
    final land = _C.bump(p, airEnd, 0.96);
    final e = _C.envelope(p, 0.08, 0.86);

    ZakioMoveKit.pauseLoop(f, e);
    b
      ..offsetY -= height * air
      ..squash += 0.11 * crouch - 0.08 * _C.bump(p, airStart, airStart + 0.14) + 0.14 * land
      ..turn += facing * 0.42 * airborne
      ..lean += facing * 0.07 * airborne
      ..antennaPerk += 0.6 * airborne - 0.3 * crouch;
    if (f.crossed(airEnd * duration)) f.jiggle += 0.08;

    _arm(b.armLeft, crouch, airborne);
    _arm(b.armRight, crouch, airborne);
    // Legs tuck a little forward while airborne, feet kept below the body.
    b.legLeft
      ..swing += 0.25 * airborne
      ..lift += 4 * airborne;
    b.legRight
      ..swing += 0.12 * airborne
      ..lift += 3 * airborne;

    f.face
      ..lookX = facing * 0.45 * airborne
      ..lookY = 0.2
      ..happyEyes = 0.5
      ..smile = 1
      ..mouthOpen = 0.15 + 0.3 * airborne
      ..blush = 1.3;
    f.faceWeight = e;
  }

  static void _arm(ZakioArmPose arm, double crouch, double airborne) {
    arm
      ..raise += -0.2 * crouch + 0.95 * airborne
      ..bend -= 0.3 * airborne;
  }

  // ─────────────────────────── effects ───────────────────────────

  static const double _dustLife = 0.4;
  static final Paint _dust = Paint();

  /// A small puff rolls out from each foot on landing.
  @override
  void paintBehind(ZakioFxFrame fx) {
    final age = (fx.t - airEnd * duration) / _dustLife;
    if (age <= 0 || age >= 1) return;
    final fade = (1 - age) * (1 - age);
    _dust.color = ZakioPalette.dust.withValues(alpha: 0.7 * fade);
    final out = 8 + 16 * _C.easeOutCubic(age);
    final rise = -2 - 6 * age;
    final radius = 3.6 * (0.8 + 1.1 * age);
    fx.canvas
      ..drawCircle(fx.footLeft + Offset(-out, rise), radius, _dust)
      ..drawCircle(fx.footRight + Offset(out, rise), radius, _dust);
  }
}
