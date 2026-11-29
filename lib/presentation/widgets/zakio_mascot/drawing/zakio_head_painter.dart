import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_eye_painter.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_face_painter.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_limb.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';

/// Draws the head, in the head's frame (the renderer applies tilt and bob):
/// antennae → hood with its light rim → face plate (dark rim, the hood's
/// shadow on its top) → cheeks, eyes, brows, mouth, tear.
///
/// Flat brand style: no outlines, at most a base, one hard shade and one
/// light per part, all from `ZakioPalette`.
class ZakioHeadPainter {
  final ZakioRig _rig = ZakioRig.instance;
  final ZakioEyePainter _eyes = ZakioEyePainter();
  final ZakioFacePainter _marks = ZakioFacePainter();

  static final Paint _hood = Paint()..color = ZakioPalette.hood;
  static final Paint _hoodLight = Paint()..color = ZakioPalette.hoodLight;
  static final Paint _ball = Paint()..color = ZakioPalette.hoodLight;
  static final Paint _ballSheen = Paint()..color = ZakioPalette.ballSheen;
  static final Paint _faceRim = Paint()
    ..color = ZakioPalette.hoodShade
    ..style = PaintingStyle.stroke
    ..strokeWidth = ZakioRig.faceRim
    ..strokeJoin = StrokeJoin.round;
  static final Paint _faceShade = Paint()..color = ZakioPalette.faceShade;
  static final Paint _face = Paint()..color = ZakioPalette.face;
  static final Paint _stalkEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final ZakioLimb _stalk = ZakioLimb();
  final Path _path = Path();
  final Path _turnedFace = Path();
  final List<Offset> _facePoints = List.filled(56, Offset.zero);

  /// Where the top of the head is in this frame (head frame) — for effects.
  Offset get top => const Offset(ZakioRig.cx, 46);

  void paint(Canvas canvas, ZakioPose pose, ZakioView view) {
    _paintAntennae(canvas, pose, view);
    final head = _rig.head;
    canvas.drawPath(head, _hoodLight);
    canvas.save();
    canvas.clipPath(head);
    canvas.translate(0, 4.5);
    canvas.drawPath(head, _hood);
    canvas.translate(0, -4.5);
    final face = _facePath(view);
    canvas.drawPath(face, _faceRim);
    canvas.drawPath(face, _faceShade);
    canvas.clipPath(face);
    canvas.translate(0, ZakioRig.faceShadeDepth);
    canvas.drawPath(face, _face);
    canvas.translate(0, -ZakioRig.faceShadeDepth);
    final lathe = _rig.headLathe;
    _marks.paintBlush(canvas, lathe, view, pose.face);
    _eyes.paint(canvas, lathe, view, pose.face);
    _marks
      ..paintBrows(canvas, lathe, view, pose.face)
      ..paintMouth(canvas, lathe, view, pose.face)
      ..paintTear(canvas, lathe, view, pose.face);
    canvas.restore();
  }

  Path _facePath(ZakioView view) {
    if (view.isFront) return _rig.face;
    final lathe = _rig.headLathe;
    for (var i = 0; i < _facePoints.length; i++) {
      _facePoints[i] = lathe.project(_rig.facePoints[i], view, limit: ZakioRig.faceLimit);
    }
    _turnedFace.reset();
    ZakioLimb.addSmoothClosed(_turnedFace, _facePoints);
    return _turnedFace;
  }

  // ─────────────────────────── antennae ───────────────────────────

  void _paintAntennae(Canvas canvas, ZakioPose pose, ZakioView view) {
    // The far antenna first, so the near one overlaps it.
    final leftFirst = view.sin >= 0;
    _paintAntenna(canvas, pose, view, leftFirst ? 1 : -1);
    _paintAntenna(canvas, pose, view, leftFirst ? -1 : 1);
  }

  void _paintAntenna(Canvas canvas, ZakioPose pose, ZakioView view, double side) {
    const cx = ZakioRig.cx;
    final root = view.turnPoint(side * ZakioRig.antennaRootX, ZakioRig.antennaRootY, ZakioRig.antennaRootZ, cx);
    final bend = view.turnPoint(side * (ZakioRig.antennaRootX + 3), 34, 2, cx);
    final ball = view.turnPoint(side * ZakioRig.antennaBallX, ZakioRig.antennaBallY, ZakioRig.antennaBallZ, cx);
    final swing = side < 0 ? pose.antennaLeft : pose.antennaRight;
    final c = math.cos(swing);
    final s = math.sin(swing);
    _stalk
      ..root = root
      ..control = _swing(bend, root, c, s)
      ..tip = _swing(ball, root, c, s)
      ..rootHalf = ZakioRig.stalkRootHalf
      ..tipHalf = ZakioRig.stalkTipHalf
      ..side = side
      ..buildOutline(_path);
    canvas.drawPath(_path, _hood);
    _paintStalkEdge(canvas, ZakioPalette.stalkLight, inner: true);
    _paintStalkEdge(canvas, ZakioPalette.stalkShade, inner: false);
    final tip = _stalk.tip;
    const r = ZakioRig.antennaBallRadius;
    canvas.drawCircle(tip, r, _ball);
    canvas.drawCircle(tip + const Offset(-r * 0.32, -r * 0.32), r * 0.3, _ballSheen);
  }

  /// [p] swung round [root] by the antenna's spring angle (cosine [c], sine [s]).
  static Offset _swing(Offset p, Offset root, double c, double s) {
    final d = p - root;
    return root + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
  }

  /// The logo's stalks: a light edge toward the head's middle, a dark one outside.
  void _paintStalkEdge(Canvas canvas, Color color, {required bool inner}) {
    final a = _stalkEdgeAt(0.15, inner);
    final b = _stalkEdgeAt(0.55, inner);
    final e = _stalkEdgeAt(0.9, inner);
    _path
      ..reset()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(2 * b.dx - (a.dx + e.dx) / 2, 2 * b.dy - (a.dy + e.dy) / 2, e.dx, e.dy);
    _stalkEdge
      ..color = color
      ..strokeWidth = 2.4;
    canvas.drawPath(_path, _stalkEdge);
  }

  Offset _stalkEdgeAt(double t, bool inner) {
    final p = _stalk.innerEdge(t, ZakioRig.cx, 1.6);
    return inner ? p : _stalk.at(t) * 2 - p;
  }
}
