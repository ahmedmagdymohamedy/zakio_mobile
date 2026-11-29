import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Hi!" — a little crouch, a pop up with the arm thrown high, a happy
/// wave with the head tilted toward the hand, then back to rest. Motion
/// marks trail the hand and a few twinkles pop beside it.
///
/// Turned away (walking), he first turns most of the way back to the child
/// to say hi — his big head would hide a hand waved from the side — and
/// waves with the arm on the side he faces; the walk goes on underneath.
final class ZakioWave extends ZakioMove {
  const ZakioWave();

  @override
  double? get seconds => 2.4;

  /// Waves per second — well below the arm spring's own frequency, or the
  /// spring would amplify it into a flap.
  static const double _hertz = 2.8;

  /// Progress windows: crouch, pop up, wave, arm down.
  static const double _upEnd = 0.2;
  static const double _waveStart = 0.18;
  static const double _downStart = 0.82;

  /// The wave pose: elbow out below the head, forearm up, so the hand
  /// waves BESIDE the big head instead of behind it.
  static const double _raise = 1.62;
  static const double _reach = 0.34;
  static const double _elbow = -0.5;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final side = ZakioMoveKit.facingSide(b.turn);
    final up = _C.easeOutBack(_C.seg(p, 0.06, _upEnd)) * (1 - _C.easeInOutSine(_C.seg(p, _downStart, 0.97)));
    final waving = _C.smooth(_C.seg(p, _waveStart, 0.28));
    final wiggle = _C.wave(f.t, _hertz) * waving;
    final arm = side > 0 ? b.armRight : b.armLeft;
    final other = side > 0 ? b.armLeft : b.armRight;
    // The forearm swings about the elbow: the hand sweeps side to side.
    arm
      ..raise += -0.18 * _C.bump(p, 0, 0.08) + _raise * up + 0.16 * up * wiggle
      ..reach += _reach * up
      ..bend += up * (_elbow - 0.32 * wiggle);
    other.raise += 0.16 * up;

    final e = _C.envelope(p, 0.12, 0.85);
    ZakioMoveKit.faceTheChild(f, e);
    b
      ..squash += 0.06 * _C.bump(p, 0, 0.09) - 0.05 * _C.bump(p, 0.09, 0.24)
      ..offsetY -= 7 * _C.hop(p, 0.07, 0.25)
      ..lean -= side * 0.03 * up
      ..headTilt += side * 0.1 * e * (1 + 0.25 * _C.wave(f.t, 1.4))
      ..antennaPerk += 0.9 * e;
    if (f.crossed(0.25 * seconds!)) f.jiggle += 0.07;

    f.face
      ..smile = 1
      ..mouthOpen = 0.36 + 0.08 * _C.wave(f.t, _hertz / 2)
      ..happyEyes = 0.55
      ..lookX = side * 0.12
      ..lookY = 0.2
      ..blush = 1.35;
    f.faceWeight = e;
  }

  // ─────────────────────────── effects ───────────────────────────

  static final Paint _mark = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.6;
  static final Paint _twinkle = Paint();
  static final Path _path = Path();

  @override
  void paintFront(ZakioFxFrame fx) {
    final p = fx.t / seconds!;
    final side = ZakioMoveKit.facingSide(fx.pose.turn);
    final hand = side > 0 ? fx.handRight : fx.handLeft;
    final shoulder = side > 0 ? fx.shoulderRight : fx.shoulderLeft;
    _paintMarks(fx.canvas, fx.t, p, hand, shoulder);
    _paintTwinkles(fx.canvas, fx.t, shoulder, side);
  }

  /// Two curved marks trailing the hand, strongest when it moves fastest.
  static void _paintMarks(Canvas canvas, double t, double p, Offset hand, Offset shoulder) {
    final strength = _C.smooth(_C.seg(p, 0.24, 0.32)) * (1 - _C.smooth(_C.seg(p, 0.72, 0.8)));
    if (strength <= 0) return;
    final speed = math.cos(2 * math.pi * _hertz * t);
    final arm = hand - shoulder;
    final along = math.atan2(arm.dy, arm.dx);
    // The hand swings round the shoulder; the marks sit on the side it left.
    final trailing = along + (speed > 0 ? -math.pi / 2 : math.pi / 2) * 0.55;
    final alpha = strength * (0.35 + 0.65 * speed.abs());
    _mark.color = ZakioPalette.sparkleSoft.withValues(alpha: 0.9 * alpha);
    for (final radius in const [19.0, 26.0]) {
      final rect = Rect.fromCircle(center: hand, radius: radius);
      canvas.drawArc(rect, trailing - 0.42, 0.84, false, _mark);
    }
  }

  /// Twinkles pop one after another up and out beside the waving hand.
  static void _paintTwinkles(Canvas canvas, double t, Offset shoulder, double side) {
    const births = [0.55, 0.85, 1.15, 1.45];
    const life = 0.65;
    final anchor = shoulder + Offset(side * 36, -92);
    for (var i = 0; i < births.length; i++) {
      final age = (t - births[i]) / life;
      if (age <= 0 || age >= 1) continue;
      final angle = -math.pi / 2 + side * (0.15 + 1.0 * ZakioFx.hash(i, 3));
      final distance = 10 + 14 * ZakioFx.hash(i, 7) + 8 * age;
      final c = anchor + Offset(math.cos(angle), math.sin(angle)) * distance;
      final pop = _C.easeOutBack(_C.seg(age, 0, 0.35)) * (1 - _C.smooth(_C.seg(age, 0.6, 1)));
      final gold = i.isEven;
      _twinkle.color = gold ? ZakioPalette.sparkle : ZakioPalette.sparkleSoft;
      ZakioFx.sparkle(_path, c, (gold ? 8 : 6.5) * pop, t * 1.5 * side);
      canvas.drawPath(_path, _twinkle);
    }
  }
}
