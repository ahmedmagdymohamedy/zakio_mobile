import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_move_kit.dart';

typedef _C = ZakioCurves;

/// "Hmm… aha!" — Zakio thinks, then gets it. He tilts his head, looks up
/// and away, and scratches the side of his head while three thought dots
/// rise beside it; then the idea lands: a little hop, arms flung up, eyes
/// and brows wide, antennae perked, and a gold burst pops over his head.
///
/// Time anything the idea should match (a puzzle snapping shut) to [ahaAt]
/// seconds after the move starts.
final class ZakioThink extends ZakioMove {
  const ZakioThink();

  static const double _seconds = 2.8;

  /// Seconds from the start to the "aha!".
  static const double ahaAt = _seconds * _aha;

  static const double _aha = 0.46;

  @override
  double? get seconds => _seconds;

  @override
  double get fxTail => 0.2;

  /// The scratching arm's pose: elbow out below the head, hand beside it —
  /// the wave's pose, held, so the hand shows beside the big head.
  static const double _raise = 1.55;
  static const double _reach = 0.3;
  static const double _elbow = -0.55;

  @override
  void apply(ZakioMoveFrame f) {
    final p = f.p;
    final b = f.body;
    final side = ZakioMoveKit.facingSide(b.turn);
    final thinking = _C.smooth(_C.seg(p, 0.04, 0.16)) * (1 - _C.smooth(_C.seg(p, _aha - 0.03, _aha + 0.02)));
    final aha = _C.easeOutBack(_C.seg(p, _aha - 0.02, _aha + 0.08)) * (1 - _C.smooth(_C.seg(p, 0.78, 0.97)));
    final scratch = 0.12 * _C.wave(f.t, 2.2) * _C.smooth(_C.seg(p, 0.12, 0.2));
    final e = _C.envelope(p, 0.06, 0.88);

    ZakioMoveKit.faceTheChild(f, e);
    ZakioMoveKit.pauseLoop(f, aha);
    final arm = side > 0 ? b.armRight : b.armLeft;
    final other = side > 0 ? b.armLeft : b.armRight;
    arm
      ..raise += _raise * thinking + scratch * thinking + 1.75 * aha
      ..reach += _reach * thinking + 0.2 * aha
      ..bend += (_elbow - scratch) * thinking - 0.25 * aha;
    other
      ..raise += 0.1 * thinking + 1.75 * aha
      ..reach += 0.2 * aha
      ..bend -= 0.25 * aha;

    b
      ..offsetY -= 14 * _C.hop(p, _aha, _aha + 0.16)
      ..squash += 0.05 * _C.bump(p, _aha - 0.06, _aha) - 0.05 * _C.bump(p, _aha, _aha + 0.06) + 0.08 * _C.bump(p, _aha + 0.15, _aha + 0.26)
      ..lean -= side * 0.04 * thinking
      ..headTilt += side * 0.16 * thinking + 0.02 * _C.wave(f.t, 0.7) * thinking
      ..antennaPerk += -0.3 * thinking + 1.5 * aha;
    if (f.crossed((_aha + 0.16) * _seconds)) f.jiggle += 0.08;

    f.face
      ..lookX = -side * 0.55 * thinking
      ..lookY = 0.35 - 1.05 * thinking - 0.25 * aha
      ..lidTop = 0.22 * thinking
      ..brow = 0.8 * thinking + aha
      ..browTilt = -0.4 * thinking
      ..browRaise = aha
      ..eyeScale = 1 + 0.14 * aha
      ..smile = 0.15 + 0.85 * aha
      ..mouthWidth = 1 - 0.35 * thinking
      ..mouthOpen = 0.08 * thinking + 0.7 * aha
      ..blush = 1 + 0.5 * aha;
    f.faceWeight = e;
  }

  // ─────────────────────────── effects ───────────────────────────

  static final Paint _paint = Paint();
  static final Path _path = Path();

  @override
  void paintFront(ZakioFxFrame fx) {
    final side = ZakioMoveKit.facingSide(fx.pose.turn);
    _paintThoughtDots(fx.canvas, fx.t, fx.headTop, side);
    _paintIdea(fx.canvas, fx.t - ahaAt, fx.headTop);
  }

  /// Three dots rise one after another on the side he looks to, growing.
  static void _paintThoughtDots(Canvas canvas, double t, Offset headTop, double side) {
    final strength = _C.smooth(_C.seg(t, 0.3, 0.5)) * (1 - _C.smooth(_C.seg(t, ahaAt - 0.15, ahaAt)));
    if (strength <= 0.01) return;
    for (var i = 0; i < 3; i++) {
      final show = _C.easeOutBack(_C.seg(t, 0.35 + 0.22 * i, 0.6 + 0.22 * i));
      if (show <= 0) continue;
      final bob = 2 * math.sin(t * 4 + i);
      final c = headTop + Offset(-side * (60 + 16 * i), 30 - 22 * i + bob);
      _paint.color = ZakioPalette.hoodLight.withValues(alpha: strength);
      canvas.drawCircle(c, (5 + 3 * i) * show, _paint);
    }
  }

  /// The idea: a gold star pops over his head with rays and twinkles.
  static void _paintIdea(Canvas canvas, double age, Offset headTop) {
    const life = 0.9;
    if (age <= 0 || age >= life) return;
    final k = age / life;
    final pop = _C.easeOutBack(_C.seg(k, 0, 0.3), 2.6) * (1 - _C.smooth(_C.seg(k, 0.7, 1)));
    final center = headTop + Offset(0, -30 - 10 * _C.easeOutCubic(k));
    _paint.color = ZakioPalette.sparkle;
    ZakioFx.sparkle(_path, center, 17 * pop, 0.2 * k);
    canvas.drawPath(_path, _paint);
    // Short rays burst out and fade.
    final rays = _C.smooth(_C.seg(k, 0.05, 0.25)) * (1 - _C.smooth(_C.seg(k, 0.45, 0.8)));
    if (rays <= 0.01) return;
    _ray
      ..color = ZakioPalette.sparkle.withValues(alpha: rays)
      ..strokeWidth = 3.2;
    for (var i = 0; i < 6; i++) {
      final a = -math.pi / 2 + (i - 2.5) * 0.5;
      final from = 24 + 10 * k;
      final to = from + 9 * rays;
      canvas.drawLine(center + Offset(math.cos(a), math.sin(a)) * from, center + Offset(math.cos(a), math.sin(a)) * to, _ray);
    }
  }

  static final Paint _ray = Paint()..strokeCap = StrokeCap.round;
}
