import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Look at this!" — Zakio turns a little toward [side] and points there
/// with his arm out, giving it two excited little pumps, eyes on it, brows
/// up and smiling; twinkles pop at his hand. Then back to the child.
///
/// Use it to show something on the screen: put the thing on the [side] he
/// points to.
final class ZakioPoint extends ZakioMove {
  /// [side] +1 points toward the viewer's right, −1 toward the left.
  const ZakioPoint(this.side);

  final double side;

  @override
  double? get seconds => 2.4;

  /// Pumps per second — well below the arm spring's own frequency.
  static const double _pumpHertz = 2.4;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final out = _C.easeOutBack(_C.seg(p, 0.06, 0.24)) * (1 - _C.smooth(_C.seg(p, 0.8, 0.97)));
    final pump = _C.bump(p, 0.26, 0.62) * _C.wave(f.t, _pumpHertz).abs();
    final e = _C.envelope(p, 0.08, 0.88);
    final arm = side > 0 ? b.armRight : b.armLeft;
    final other = side > 0 ? b.armLeft : b.armRight;

    // Back from a walk's turn first, then his own small turn toward [side].
    ZakioMoveKit.faceTheChild(f, e);
    arm
      ..raise += 1.2 * out + 0.16 * pump
      ..reach += 0.32 * out
      ..swing += 0.25 * out
      ..bend -= 0.18 * out;
    other.raise += 0.12 * out;
    b
      ..turn += side * 0.32 * e
      ..headTurn += side * 0.12 * e
      ..lean += side * 0.05 * out
      ..headTilt += side * 0.08 * e
      ..offsetY -= 3 * pump
      ..antennaPerk += 0.9 * e;

    f.face
      ..lookX = side * 0.85
      ..lookY = 0.15
      ..browRaise = 0.6
      ..brow = 0.5
      ..smile = 1
      ..mouthOpen = 0.3 + 0.15 * pump
      ..happyEyes = 0.25
      ..blush = 1.3;
    f.faceWeight = e;
  }

  // ─────────────────────────── effects ───────────────────────────

  static final Paint _paint = Paint();
  static final Path _path = Path();

  /// Twinkles pop just past the pointing hand, one after another.
  @override
  void paintFront(ZakioFxFrame fx) {
    final hand = side > 0 ? fx.handRight : fx.handLeft;
    final shoulder = side > 0 ? fx.shoulderRight : fx.shoulderLeft;
    final along = hand - shoulder;
    final length = along.distance;
    if (length < 1) return;
    final dir = along / length;
    const births = [0.6, 0.85, 1.1, 1.35];
    const life = 0.5;
    for (var i = 0; i < births.length; i++) {
      final age = (fx.t - births[i]) / life;
      if (age <= 0 || age >= 1) continue;
      final spread = (ZakioFx.hash(i, 9) - 0.5) * 1.1;
      final angle = math.atan2(dir.dy, dir.dx) + spread;
      final c = hand + Offset(math.cos(angle), math.sin(angle)) * (18 + 18 * age);
      final pop = _C.easeOutBack(_C.seg(age, 0, 0.35)) * (1 - _C.smooth(_C.seg(age, 0.55, 1)));
      _paint.color = i.isEven ? ZakioPalette.sparkle : ZakioPalette.hoodLight;
      ZakioFx.sparkle(_path, c, (i.isEven ? 10 : 7) * pop, age * 2 * side);
      fx.canvas.drawPath(_path, _paint);
    }
  }
}
