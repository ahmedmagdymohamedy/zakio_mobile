import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Oh no…" — gentle and short: a sigh, he sits down hugging his knees, his
/// antennae droop, worried eyes well up and one tear rolls down his cheek
/// while a little rain cloud drizzles beside him. Then he takes a breath,
/// stands back up and is himself again — sad never lasts
/// (`.ai/rules/zakio_mascot.md`). While walking he stops for it and walks on.
final class ZakioSad extends ZakioMove {
  const ZakioSad();

  @override
  double? get seconds => 4.4;

  @override
  double get fxTail => 0.2;

  /// Progress windows: sigh, sit, the sad moment, getting back up.
  static const double _sitStart = 0.08;
  static const double _sitEnd = 0.26;
  static const double _upStart = 0.8;
  static const double _upEnd = 0.96;

  /// How far he sinks to sit on the floor (design units).
  static const double _sitDrop = 20;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final sit = _C.smooth(_C.seg(p, _sitStart, _sitEnd)) * (1 - _C.smooth(_C.seg(p, _upStart, _upEnd)));
    final sad = _C.smooth(_C.seg(p, 0.04, 0.2)) * (1 - _C.smooth(_C.seg(p, 0.82, 0.97)));
    final sniffle = _C.bump(p, 0.44, 0.48) + _C.bump(p, 0.58, 0.62) + 0.6 * _C.bump(p, 0.7, 0.73);

    ZakioMoveKit.faceTheChild(f, sad);
    ZakioMoveKit.pauseLoop(f, sad);
    b
      ..offsetY += _sitDrop * sit - 1.6 * sniffle
      ..squash += -0.05 * _C.bump(p, 0, 0.08) + 0.04 * _C.bump(p, 0.06, 0.14) + 0.025 * sniffle - 0.04 * _C.bump(p, _upStart, _upEnd)
      ..headLift += 5 * sit
      ..headTilt += -0.09 * sad + 0.03 * sad * _C.wave(f.t, 0.6)
      ..antennaPerk -= 1.3 * sad;
    if (f.crossed(_sitEnd * seconds!)) f.jiggle += 0.06;

    // Knees pulled up toward the child and a little apart, hands resting on
    // them — the knees show either side of the badge.
    _knee(b.legLeft, sit);
    _knee(b.legRight, sit);
    _hug(b.armLeft, sit);
    _hug(b.armRight, sit);

    f.face
      ..lidTop = 0.3
      ..lidTilt = -1
      ..brow = 0.8
      ..browTilt = -1
      ..smile = -0.8
      ..mouthWidth = 0.8
      ..teary = 0.9 * _C.smooth(_C.seg(p, 0.2, 0.34)) * (1 - _C.smooth(_C.seg(p, 0.78, 0.9)))
      ..lookX = -0.15
      ..lookY = 0.75
      ..blush = 0.7;
    f.faceWeight = sad;
    f.face.tear = _C.seg(p, 0.36, 0.7);
  }

  static void _knee(ZakioLegPose leg, double sit) {
    leg
      ..swing += 1.1 * sit
      ..spread += 0.9 * sit;
  }

  static void _hug(ZakioArmPose arm, double sit) {
    arm
      ..swing += 0.4 * sit
      ..raise -= 0.45 * sit
      ..bend -= 0.1 * sit;
  }

  // ─────────────────────────── effects ───────────────────────────

  static final Paint _rain = Paint()
    ..color = ZakioPalette.rain
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round;

  /// Where the cloud hangs: up beside his head.
  static const Offset _cloudAt = Offset(ZakioMetrics.centerX + 78, 40);

  @override
  void paintFront(ZakioFxFrame fx) {
    final p = fx.t / seconds!;
    final show = _C.smooth(_C.seg(p, 0.16, 0.3)) * (1 - _C.smooth(_C.seg(p, 0.78, 0.92)));
    if (show <= 0.01) return;
    // It drifts in from the side and bobs as it hangs there.
    final at = _cloudAt + Offset(26 * (1 - show), 2.5 * math.sin(fx.t * 1.6));
    _paintRain(fx.canvas, fx.t, at, show);
    ZakioFx.cloud(fx.canvas, at, 50, ZakioPalette.cloud, ZakioPalette.cloudShade, show);
  }

  /// A light drizzle: short drops falling from the cloud and fading out.
  static void _paintRain(Canvas canvas, double t, Offset cloud, double strength) {
    const drops = 6;
    const fall = 44.0;
    for (var i = 0; i < drops; i++) {
      final cycle = t / 0.7 + ZakioFx.hash(i, 5);
      final k = cycle - cycle.floorToDouble();
      final x = cloud.dx - 16 + 32 * (i + 0.5) / drops + 3 * ZakioFx.hash(i, 6);
      final y = cloud.dy + 14 + k * fall;
      _rain.color = ZakioPalette.rain.withValues(alpha: strength * (1 - k));
      canvas.drawLine(Offset(x, y), Offset(x - 1.2, y + 6), _rain);
    }
  }
}
