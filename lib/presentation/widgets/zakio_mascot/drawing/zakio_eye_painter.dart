import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';

/// Draws Zakio's eyes: the logo's socket, iris, pupil and glints, with real
/// eyelids in the face's own white that slide over them — a blink, a happy
/// ◠ squint, a sleepy or worried droop are numbers, not drawings — and a
/// sad eye wells up with blue along its bottom.
///
/// Each eye is a mark on the round head, so as Zakio turns it slides round
/// and narrows; the far eye disappears past the edge.
class ZakioEyePainter {
  static final Paint _ring = Paint()..color = ZakioPalette.eyeRing;
  static final Paint _iris = Paint()..color = ZakioPalette.iris;
  static final Paint _pupil = Paint()..color = ZakioPalette.pupil;
  static final Paint _glint = Paint()..color = ZakioPalette.glint;
  static final Paint _lid = Paint()..color = ZakioPalette.face;
  static final Paint _teary = Paint()..color = ZakioPalette.teary;
  static final Paint _lash = Paint()
    ..color = ZakioPalette.hoodShade
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Path _path = Path();

  /// Eyes narrower than this (seen almost edge-on) are not drawn.
  static const double _minSqueeze = 0.08;

  void paint(Canvas canvas, ZakioLathe head, ZakioView view, ZakioFace face) {
    _paintEye(canvas, head, view, face, -1);
    _paintEye(canvas, head, view, face, 1);
  }

  void _paintEye(Canvas canvas, ZakioLathe head, ZakioView view, ZakioFace face, double side) {
    final rest = ZakioRig.eyeCenter(side);
    final squeeze = head.squeeze(rest, view);
    if (squeeze < _minSqueeze) return;
    final c = head.project(rest, view);
    final ry = ZakioRig.eyeRadius * face.eyeScale;
    final rx = ry * squeeze;
    final blink = ZakioCurves.clamp01(side < 0 ? face.closeLeft : face.closeRight);
    final closure = ZakioCurves.clamp01(face.lidTop + (1 - face.lidTop) * blink);
    final happy = ZakioCurves.clamp01(face.happyEyes);

    if (closure > 0.97) {
      _paintClosed(canvas, c, rx, ry, face.closedStyle == ZakioClosedEye.happy || happy > 0.5);
      return;
    }

    final eye = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
    canvas.save();
    canvas.clipRRect(RRect.fromRectXY(eye.inflate(0.6), rx + 0.6, ry + 0.6));
    canvas.drawOval(eye, _ring);
    _paintIris(canvas, c, squeeze, face);
    _paintTeary(canvas, c, rx, ry, face.teary);
    _paintLids(canvas, c, rx, ry, closure, happy, face.lidTilt * (1 - blink), side);
    canvas.restore();
  }

  void _paintIris(Canvas canvas, Offset c, double squeeze, ZakioFace face) {
    final scale = face.eyeScale;
    final lookX = face.lookX.clamp(-1.0, 1.0);
    final lookY = face.lookY.clamp(-1.0, 1.0);
    final iris = c + Offset((ZakioRig.irisRestX + lookX * 3.2) * squeeze, lookY * 3.6) * scale;
    final irisRadius = ZakioRig.irisRadius * scale;
    canvas.drawOval(Rect.fromCenter(center: iris, width: irisRadius * 2 * squeeze, height: irisRadius * 2), _iris);
    final pupil = iris + Offset(lookX * 1.6 * squeeze, lookY * 1.2) * scale;
    final pupilRadius = ZakioRig.pupilRadius * face.pupilScale * scale;
    canvas.drawOval(Rect.fromCenter(center: pupil, width: pupilRadius * 2 * squeeze, height: pupilRadius * 2), _pupil);
    // Glints are reflections: they stay round as the eye turns.
    final glintShift = math.max(squeeze, 0.55);
    canvas.drawCircle(iris + Offset(ZakioRig.glintOffset.dx * glintShift, ZakioRig.glintOffset.dy) * scale, ZakioRig.glintRadius * scale, _glint);
    canvas.drawCircle(iris + Offset(ZakioRig.smallGlintOffset.dx * glintShift, ZakioRig.smallGlintOffset.dy) * scale, ZakioRig.smallGlintRadius * scale, _glint);
  }

  /// Tears welling up: a blue pool rising from the bottom of the eye, with
  /// a shine on it.
  void _paintTeary(Canvas canvas, Offset c, double rx, double ry, double teary) {
    final t = ZakioCurves.clamp01(teary);
    if (t < 0.02) return;
    final pool = Rect.fromCenter(center: Offset(c.dx, c.dy + ry), width: rx * 2.4, height: ry * 1.1 * t);
    canvas.drawOval(pool, _teary);
    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx - rx * 0.3, pool.top + ry * 0.12 * t), width: rx * 0.7, height: ry * 0.08 * t), _glint);
  }

  /// The upper lid comes down with [closure], slanted by [tilt] (+ cross,
  /// − worried); the lower lid rises into a ◠ with [happy]. Both are the
  /// face's white, with a lash on the upper edge.
  void _paintLids(Canvas canvas, Offset c, double rx, double ry, double closure, double happy, double tilt, double side) {
    final x0 = c.dx - rx * 1.25;
    final x1 = c.dx + rx * 1.25;
    if (happy > 0.01) {
      final edge = ZakioCurves.lerp(c.dy + ry + 1, c.dy + ry * 0.2, happy);
      final arch = ry * 0.55 * happy;
      _path
        ..reset()
        ..moveTo(x0, edge + arch)
        ..quadraticBezierTo(c.dx, edge - arch, x1, edge + arch)
        ..lineTo(x1, c.dy + ry + 4)
        ..lineTo(x0, c.dy + ry + 4)
        ..close();
      canvas.drawPath(_path, _lid);
    }
    if (closure <= 0.01) return;
    final edge = ZakioCurves.lerp(c.dy - ry - 1.5, c.dy + ry * 0.3, closure);
    final sag = ry * 0.32;
    // The slant lifts (worried) or drops (cross) the corner by the nose.
    final innerDrop = tilt * ry * 0.55;
    final outerDrop = -tilt * ry * 0.2;
    final y0 = edge - sag + (side < 0 ? outerDrop : innerDrop);
    final y1 = edge - sag + (side < 0 ? innerDrop : outerDrop);
    final yc = edge + sag + (innerDrop + outerDrop) / 2;
    _path
      ..reset()
      ..moveTo(x0, y0)
      ..quadraticBezierTo(c.dx, yc, x1, y1)
      ..lineTo(x1, c.dy - ry - 4)
      ..lineTo(x0, c.dy - ry - 4)
      ..close();
    canvas.drawPath(_path, _lid);
    _path
      ..reset()
      ..moveTo(x0, y0)
      ..quadraticBezierTo(c.dx, yc, x1, y1);
    _lash.strokeWidth = ry * (0.1 + 0.08 * closure);
    canvas.drawPath(_path, _lash);
  }

  /// ‿ for a plain closed eye, ^ for a happy one.
  void _paintClosed(Canvas canvas, Offset c, double rx, double ry, bool happy) {
    final half = rx * 0.78;
    final y = c.dy + ry * (happy ? 0.1 : 0.25);
    final bow = ry * (happy ? -0.42 : 0.36);
    _path
      ..reset()
      ..moveTo(c.dx - half, y)
      ..quadraticBezierTo(c.dx, y + bow * 2, c.dx + half, y);
    _lash.strokeWidth = ry * 0.2;
    canvas.drawPath(_path, _lash);
  }
}
