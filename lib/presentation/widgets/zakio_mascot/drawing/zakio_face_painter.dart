import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';

/// Draws the face's marks around the eyes, in the logo's flat style:
/// cheeks, brows (only to emote), the mouth and a rolling tear. Every mark
/// sits on the round head, so it slides and narrows as Zakio turns.
class ZakioFacePainter {
  static final Paint _blush = Paint();
  static final Paint _brow = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3.8;
  static final Paint _mouthLine = Paint()
    ..color = ZakioPalette.mouth
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final Paint _mouthInside = Paint()..color = ZakioPalette.mouthInside;
  static final Paint _tongue = Paint()..color = ZakioPalette.tongue;
  static final Paint _tear = Paint();

  final Path _path = Path();

  void paintBlush(Canvas canvas, ZakioLathe head, ZakioView view, ZakioFace face) {
    if (face.blush < 0.02) return;
    final grow = 1 + math.max(0.0, face.blush - 1) * 0.6;
    _blush.color = ZakioPalette.blush.withValues(alpha: ZakioCurves.clamp01(face.blush));
    for (final side in const [-1.0, 1.0]) {
      final rest = Offset(ZakioRig.cx + side * ZakioRig.blushSpacing, ZakioRig.blushY);
      final squeeze = head.squeeze(rest, view);
      if (squeeze < 0.05) continue;
      final c = head.project(rest, view);
      canvas.drawOval(Rect.fromCenter(center: c, width: ZakioRig.blushRadiusX * 2 * grow * squeeze, height: ZakioRig.blushRadiusY * 2 * grow), _blush);
    }
  }

  /// Brows grow in to emote: +tilt is cross (inner ends down), −tilt is
  /// worried (inner ends up).
  void paintBrows(Canvas canvas, ZakioLathe head, ZakioView view, ZakioFace face) {
    final strength = ZakioCurves.clamp01(face.brow);
    if (strength < 0.02) return;
    _brow.color = ZakioPalette.hoodShade.withValues(alpha: strength);
    for (final side in const [-1.0, 1.0]) {
      final e = ZakioRig.eyeCenter(side);
      final base = e.dy - ZakioRig.eyeRadius * face.eyeScale - ZakioRig.browLift - face.browRaise * 6;
      final inner = Offset(e.dx - side * ZakioRig.browHalfLength, base + face.browTilt * 4.5);
      final outer = Offset(e.dx + side * ZakioRig.browHalfLength, base - face.browTilt * 1.5);
      final a = head.project(outer, view);
      final b = head.project(Offset(e.dx, (inner.dy + outer.dy) / 2 - 3), view);
      final z = head.project(inner, view);
      if (view.depth < 0) continue;
      _path
        ..reset()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(b.dx, b.dy, z.dx, z.dy);
      canvas.drawPath(_path, _brow);
    }
  }

  void paintMouth(Canvas canvas, ZakioLathe head, ZakioView view, ZakioFace face) {
    const m = ZakioRig.mouth;
    final open = ZakioCurves.clamp01(face.mouthOpen);
    final halfWidth = ZakioRig.mouthHalfWidth * face.mouthWidth * (1 + 0.15 * open);
    final cornerY = m.dy - face.smile * 2.4;
    final sag = 5 * face.smile;
    final left = head.project(Offset(m.dx - halfWidth, cornerY), view);
    final right = head.project(Offset(m.dx + halfWidth, cornerY), view);
    final top = head.project(Offset(m.dx, cornerY + 2 * sag * (1 - 0.6 * open)), view);
    if (view.depth < 0) return;
    _mouthLine.strokeWidth = ZakioRig.mouthStroke;
    _path
      ..reset()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(top.dx, top.dy, right.dx, right.dy);
    if (open < 0.03) {
      canvas.drawPath(_path, _mouthLine);
      return;
    }
    final bottom = head.project(Offset(m.dx, cornerY + 2 * (sag + open * 12)), view);
    _path
      ..quadraticBezierTo(bottom.dx, bottom.dy, left.dx, left.dy)
      ..close();
    canvas.drawPath(_path, _mouthInside);
    canvas.save();
    canvas.clipPath(_path);
    // The quadratic's lowest point is halfway to its control point.
    final deepest = (cornerY + bottom.dy) / 2;
    canvas.drawOval(Rect.fromCenter(center: Offset(top.dx, deepest - 3 * open), width: (right.dx - left.dx) * 0.65, height: 10 * open), _tongue);
    canvas.restore();
    _mouthLine.strokeWidth = ZakioRig.mouthStroke * 0.8;
    canvas.drawPath(_path, _mouthLine);
  }

  /// A tear rolls from under the right eye down the cheek and fades.
  void paintTear(Canvas canvas, ZakioLathe head, ZakioView view, ZakioFace face) {
    final t = face.tear;
    if (t <= 0.001) return;
    final start = ZakioRig.eyeCenter(1) + const Offset(ZakioRig.eyeRadius * 0.4, ZakioRig.eyeRadius * 0.75);
    final p = head.project(start + Offset(t * 2.5, t * 26), view);
    if (view.depth < 0) return;
    final fade = t < 0.8 ? 1.0 : (1 - t) / 0.2;
    final size = 4.4 * ZakioCurves.smooth(t * 5);
    if (size < 0.2) return;
    _path
      ..reset()
      ..moveTo(p.dx, p.dy - size * 2.2)
      ..quadraticBezierTo(p.dx + size * 1.2, p.dy - size * 0.4, p.dx + size, p.dy)
      ..arcToPoint(Offset(p.dx - size, p.dy), radius: Radius.circular(size))
      ..quadraticBezierTo(p.dx - size * 1.2, p.dy - size * 0.4, p.dx, p.dy - size * 2.2)
      ..close();
    _tear.color = ZakioPalette.tear.withValues(alpha: fade);
    canvas.drawPath(_path, _tear);
    _tear.color = ZakioPalette.tearShine.withValues(alpha: fade);
    canvas.drawCircle(p + Offset(-size * 0.35, -size * 0.25), size * 0.3, _tear);
  }
}
