import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_palette.dart';

/// Drawing helpers shared by scenes, so each prop is written once. Flat brand
/// style: a face, one hard-edged lip below it, at most one shine — no
/// outlines, no blur. Paints and paths are reused; nothing is built per frame.
abstract final class ZakioSceneKit {
  static final Paint _fill = Paint();
  static final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  /// The soft ground Zakio stands on: an oval in the theme's raised surface.
  static void floor(ZakioSceneFrame f, Offset center, double radiusX, double radiusY) => oval(f, center, radiusX, radiusY, f.colors.surfaceRaised);

  /// A flat oval (a hill, a floor, a shadow).
  static void oval(ZakioSceneFrame f, Offset center, double radiusX, double radiusY, Color color, {double alpha = 1}) {
    _fill.color = f.tint(color, alpha);
    f.canvas.drawOval(Rect.fromCenter(center: center, width: radiusX * 2, height: radiusY * 2), _fill);
  }

  /// A chunky block: [face] standing [depth] above its [lip], like the app's
  /// buttons. [alpha] fades it on top of the scene's own fade.
  static void block(ZakioSceneFrame f, Rect rect, double radius, Color face, Color lip, {double depth = 6, double alpha = 1}) {
    final corner = Radius.circular(radius);
    _fill.color = f.tint(lip, alpha);
    f.canvas.drawRRect(RRect.fromRectAndRadius(rect.translate(0, depth), corner), _fill);
    _fill.color = f.tint(face, alpha);
    f.canvas.drawRRect(RRect.fromRectAndRadius(rect, corner), _fill);
  }

  /// A balloon on a string, its knot at [knot]: a lip crescent on the lower
  /// side, a shine up top. [sway] tips it (radians).
  static void balloon(ZakioSceneFrame f, Offset knot, double width, Color face, Color lip, {double sway = 0, double alpha = 1}) {
    final height = width * 1.22;
    final canvas = f.canvas;
    final stringEnd = knot + Offset(-sway * 40, width * 1.5);
    _stroke
      ..color = f.tint(f.colors.textMuted, 0.7 * alpha)
      ..strokeWidth = 1.6;
    _path
      ..reset()
      ..moveTo(knot.dx, knot.dy)
      ..quadraticBezierTo(knot.dx + width * 0.35, knot.dy + width * 0.7, stringEnd.dx, stringEnd.dy);
    canvas.drawPath(_path, _stroke);

    canvas.save();
    canvas.translate(knot.dx, knot.dy);
    canvas.rotate(sway);
    final body = Rect.fromCenter(center: Offset(0, -height / 2), width: width, height: height);
    _fill.color = f.tint(lip, alpha);
    canvas.drawOval(body, _fill);
    canvas.drawPath(
      _path
        ..reset()
        ..moveTo(-width * 0.12, width * 0.1)
        ..lineTo(width * 0.12, width * 0.1)
        ..lineTo(0, -width * 0.06)
        ..close(),
      _fill,
    );
    _fill.color = f.tint(face, alpha);
    canvas.drawOval(Rect.fromLTRB(body.left, body.top, body.right - width * 0.1, body.bottom - width * 0.1), _fill);
    _fill.color = f.tint(ZakioScenePalette.shine, 0.55 * alpha);
    canvas.drawOval(Rect.fromCenter(center: Offset(-width * 0.2, -height * 0.7), width: width * 0.2, height: width * 0.3), _fill);
    canvas.restore();
  }

  /// A five-point star of outer radius [radius] centred on [c], turned by
  /// [rotation].
  static void star(ZakioSceneFrame f, Offset c, double radius, Color color, {double rotation = 0, double alpha = 1}) {
    if (radius <= 0.1) return;
    _path.reset();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.48;
      final a = -math.pi / 2 + rotation + i * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      i == 0 ? _path.moveTo(p.dx, p.dy) : _path.lineTo(p.dx, p.dy);
    }
    _path.close();
    _fill.color = f.tint(color, alpha);
    f.canvas.drawPath(_path, _fill);
  }

  /// A filled circle.
  static void dot(ZakioSceneFrame f, Offset c, double radius, Color color, {double alpha = 1}) {
    if (radius <= 0.1) return;
    _fill.color = f.tint(color, alpha);
    f.canvas.drawCircle(c, radius, _fill);
  }

  /// A round-capped line.
  static void line(ZakioSceneFrame f, Offset from, Offset to, Color color, double width, {double alpha = 1}) {
    _stroke
      ..color = f.tint(color, alpha)
      ..strokeWidth = width;
    f.canvas.drawLine(from, to, _stroke);
  }

  static final Path _path = Path();
}
