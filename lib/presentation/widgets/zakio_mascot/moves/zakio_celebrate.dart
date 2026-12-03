import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Yay!" — a deep crouch, a big jump with both arms flung up in a V and the
/// feet dangling and fluttering, laughing ^ ^ eyes and a wide-open mouth; confetti in the
/// brand's colours bursts over him and twinkles pop round him; he lands
/// with a squash and bounces once more for joy. While walking he stops,
/// turns to the child, celebrates, and walks on.
final class ZakioCelebrate extends ZakioMove {
  const ZakioCelebrate();

  @override
  double? get seconds => 2.6;

  @override
  double get fxTail => 0.3;

  /// Progress windows: crouch, the big jump, the little hop.
  static const double _jumpStart = 0.12;
  static const double _jumpEnd = 0.46;
  static const double _hopStart = 0.56;
  static const double _hopEnd = 0.76;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final crouch = _C.smooth(_C.seg(p, 0, _jumpStart)) * (1 - _C.seg(p, _jumpStart, _jumpStart + 0.04));
    final jump = _C.hop(p, _jumpStart, _jumpEnd);
    final hop = _C.hop(p, _hopStart, _hopEnd);
    final air = jump + 0.45 * hop;
    final arms = _C.easeOutBack(_C.seg(p, 0.1, 0.22)) * (1 - _C.smooth(_C.seg(p, 0.84, 1)));
    final e = _C.envelope(p, 0.08, 0.88);

    ZakioMoveKit.faceTheChild(f, e);
    ZakioMoveKit.pauseLoop(f, e);
    b
      ..offsetY -= 44 * jump + 18 * hop
      ..squash += 0.15 * crouch - 0.16 * _C.bump(p, _jumpStart, 0.24) + 0.17 * _C.bump(p, _jumpEnd, 0.55) + 0.1 * _C.bump(p, _hopEnd, 0.84)
      ..headTilt += 0.07 * e * _C.wave(f.t, 2.2)
      ..antennaPerk += 1.1 * e - 0.4 * crouch;
    if (f.crossed(_jumpEnd * seconds!)) f.jiggle += 0.12;
    if (f.crossed(_hopEnd * seconds!)) f.jiggle += 0.07;

    // Arms flung up into a wide V, shaking with joy.
    final shake = 0.12 * arms * _C.wave(f.t, 5);
    _fling(b.armLeft, crouch, arms, shake);
    _fling(b.armRight, crouch, arms, shake);
    // Feet dangle a little forward and flutter in the air — kept low enough
    // that the round feet always show below the body.
    final flutter = 0.22 * air * _C.wave(f.t, 4);
    b.legLeft
      ..swing += 0.3 * air + flutter
      ..lift += 5 * air;
    b.legRight
      ..swing += 0.15 * air - flutter
      ..lift += 4 * air;

    // Smiling eyes through the crouch, shut into ^ ^ only while the face is
    // fully blended in, open again before it blends out — lids lowered
    // halfway would read as grumpy.
    final laugh = _C.smooth(_C.seg(p, 0.09, 0.14)) * (1 - _C.smooth(_C.seg(p, 0.8, 0.86)));
    f.face
      ..closeLeft = laugh
      ..closeRight = laugh
      ..closedStyle = ZakioClosedEye.happy
      ..happyEyes = 1
      ..smile = 1
      ..mouthOpen = 0.85
      ..mouthWidth = 1.1
      ..blush = 1.6;
    f.faceWeight = e;
  }

  static void _fling(ZakioArmPose arm, double crouch, double arms, double shake) {
    arm
      ..raise += -0.25 * crouch + 1.7 * arms + shake
      ..reach += 0.25 * arms
      ..bend -= 0.3 * arms;
  }

  // ─────────────────────────── effects ───────────────────────────

  /// When the confetti bursts (seconds) — near the top of the jump.
  static const double _burst = 0.45;
  static const int _pieces = 20;
  static const double _confettiLife = 1.9;

  static final Paint _paint = Paint();
  static final Path _path = Path();

  @override
  void paintFront(ZakioFxFrame fx) {
    _paintConfetti(fx.canvas, fx.t - _burst);
    _paintTwinkles(fx.canvas, fx.t);
  }

  /// Strips fly up and out from above the jump, then flutter down, spinning.
  static void _paintConfetti(Canvas canvas, double age) {
    if (age <= 0 || age >= _confettiLife) return;
    const origin = Offset(ZakioMetrics.centerX, ZakioRig.antennaBallY - 30);
    final fade = 1 - _C.smooth(_C.seg(age, _confettiLife - 0.45, _confettiLife));
    for (var i = 0; i < _pieces; i++) {
      final angle = -math.pi / 2 + (ZakioFx.hash(i, 1) * 2 - 1) * 1.4;
      final speed = 150 + 110 * ZakioFx.hash(i, 2);
      // Fast out, then air drag takes over and gravity floats it down.
      final travel = speed * (1 - math.exp(-age * 3.2)) / 3.2;
      final fall = 58 * age * age;
      final flutter = 5 * math.sin(age * 7 + i);
      final c = origin + Offset(math.cos(angle) * travel + flutter, math.sin(angle) * travel + fall);
      final spin = age * (5 + 6 * ZakioFx.hash(i, 3)) + i;
      final color = ZakioPalette.confetti[i % ZakioPalette.confetti.length];
      _paint.color = color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(spin);
      // A strip seen turning: its width breathes as it spins.
      canvas.drawRRect(RRect.fromRectXY(Rect.fromCenter(center: Offset.zero, width: 7.5 * math.cos(spin * 0.7).abs() + 2, height: 3.2), 1.2, 1.2), _paint);
      canvas.restore();
    }
  }

  /// White and gold twinkles pop round him, one after another.
  static void _paintTwinkles(Canvas canvas, double t) {
    const spots = [Offset(26, 150), Offset(214, 140), Offset(18, 232), Offset(222, 224), Offset(44, 92), Offset(196, 84)];
    const life = 0.55;
    for (var i = 0; i < spots.length; i++) {
      final age = (t - 0.4 - 0.22 * i) / life;
      if (age <= 0 || age >= 1) continue;
      final pop = _C.easeOutBack(_C.seg(age, 0, 0.35)) * (1 - _C.smooth(_C.seg(age, 0.55, 1)));
      _paint.color = i.isEven ? ZakioPalette.sparkleWhite : ZakioPalette.sparkle;
      ZakioFx.sparkle(_path, spots[i], (i.isEven ? 9 : 6.5) * pop, t * 1.2);
      canvas.drawPath(_path, _paint);
    }
  }
}
