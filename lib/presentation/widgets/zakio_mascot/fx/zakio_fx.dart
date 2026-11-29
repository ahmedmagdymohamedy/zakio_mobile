import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';

/// Everything a move's effects may draw with for one frame. Reused every
/// frame. The canvas is in design units (the 240 × 300 canvas), not tied to
/// the body: dust stays on the floor while Zakio leans and squashes.
class ZakioFxFrame {
  late Canvas canvas;
  late ZakioPose pose;

  /// Seconds into the move — still counting during its effects tail.
  double t = 0;

  /// The move's blend (loops), 1 for one-shots.
  double weight = 1;

  /// Where the body parts are this frame, from the renderer — effects ask,
  /// they never guess positions.
  Offset shoulderLeft = Offset.zero;
  Offset shoulderRight = Offset.zero;
  Offset handLeft = Offset.zero;
  Offset handRight = Offset.zero;
  Offset footLeft = Offset.zero;
  Offset footRight = Offset.zero;
  Offset headTop = Offset.zero;
}

/// Shared helpers for effects. Effects are stateless: a particle's place is
/// computed from its index and the clock, never stored.
abstract final class ZakioFx {
  /// A stable pseudo-random 0…1 for ([a], [b]).
  static double hash(int a, [int b = 0]) {
    final v = math.sin(a * 12.9898 + b * 78.233 + 0.5) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// 0…1 → 0…1…0 (half a sine): a particle's life fade.
  static double arc(double p) => math.sin(math.pi * p.clamp(0.0, 1.0));

  /// Writes a four-point twinkle star (curved sides) centred on [c].
  static void sparkle(Path path, Offset c, double r, [double rotation = 0]) {
    path.reset();
    final pinch = r * 0.18;
    for (var i = 0; i < 4; i++) {
      final a = rotation + i * math.pi / 2;
      final tip = c + Offset(math.cos(a), math.sin(a)) * r;
      final next = c + Offset(math.cos(a + math.pi / 2), math.sin(a + math.pi / 2)) * r;
      final mid = a + math.pi / 4;
      final control = c + Offset(math.cos(mid), math.sin(mid)) * pinch;
      if (i == 0) path.moveTo(tip.dx, tip.dy);
      path.quadraticBezierTo(control.dx, control.dy, next.dx, next.dy);
    }
    path.close();
  }

  static final Paint _cloud = Paint();

  /// A flat cloud: four round puffs on a soft base, [width] wide at
  /// [center], with a darker belly. [alpha] fades it in and out.
  static void cloud(Canvas canvas, Offset center, double width, Color fill, Color belly, double alpha) {
    if (alpha <= 0.01) return;
    final u = width / 10;
    _cloud.color = fill.withValues(alpha: alpha);
    for (var i = 0; i < _puffCenters.length; i++) {
      canvas.drawCircle(center + _puffCenters[i] * u, _puffRadii[i] * u, _cloud);
    }
    final base = Rect.fromLTRB(center.dx - 4.4 * u, center.dy - 0.4 * u, center.dx + 4.8 * u, center.dy + 2.5 * u);
    canvas.drawRRect(RRect.fromRectXY(base, 1.4 * u, 1.4 * u), _cloud);
    _cloud.color = belly.withValues(alpha: alpha);
    canvas.drawRRect(RRect.fromRectXY(Rect.fromLTRB(base.left + 0.6 * u, base.bottom - 1.1 * u, base.right - 0.6 * u, base.bottom), 1.1 * u, 1.1 * u), _cloud);
  }

  /// The cloud's four round puffs (centre and radius, in tenths of its width).
  static const List<Offset> _puffCenters = [Offset(-3, 0.6), Offset(-0.8, -1), Offset(1.9, -0.4), Offset(3.4, 0.9)];
  static const List<double> _puffRadii = [2, 2.6, 2.2, 1.6];

  static final Map<int, Shader> _softShaders = {};
  static final Paint _softPaint = Paint();

  /// A soft round light with no blur: a cached unit radial gradient scaled
  /// to an [rx] × [ry] oval at [c]. [alpha] scales it.
  static void softLight(Canvas canvas, Color color, Offset c, double rx, double ry, double alpha) {
    if (alpha <= 0.004 || rx <= 0 || ry <= 0) return;
    final shader = _softShaders[color.toARGB32()] ??= ui.Gradient.radial(Offset.zero, 1, [color, color.withValues(alpha: 0)]);
    _softPaint
      ..shader = shader
      ..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0));
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(rx, ry);
    canvas.drawCircle(Offset.zero, 1, _softPaint);
    canvas.restore();
  }
}
