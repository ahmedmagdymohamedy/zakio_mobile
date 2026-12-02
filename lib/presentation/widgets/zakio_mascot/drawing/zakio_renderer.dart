import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_body_painter.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_head_painter.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_limb.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_controller.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';

/// Paints one Zakio from a [ZakioPose] on any `Canvas` — the widget, an
/// image export, a review render.
///
/// Order, back → front: floor shadow → back-light → the moves' back effects
/// → far arm, legs → torso (+ badge) → near arms → head (antennae, hood,
/// face) → the moves' front effects.
///
/// Performance: shapes are built once in [ZakioRig]; paints are static; a
/// frame only moves points into reused paths. No `saveLayer`, no blur.
class ZakioRenderer {
  final ZakioRig _rig = ZakioRig.instance;
  final ZakioBodyPainter _body = ZakioBodyPainter();
  final ZakioHeadPainter _head = ZakioHeadPainter();

  final ZakioView _bodyView = ZakioView();
  final ZakioView _headView = ZakioView();
  final ZakioLimb _armLeft = ZakioLimb();
  final ZakioLimb _armRight = ZakioLimb();
  final ZakioLimb _legLeft = ZakioLimb();
  final ZakioLimb _legRight = ZakioLimb();
  final Path _footLeft = Path();
  final Path _footRight = Path();
  final List<Offset> _footPoints = List.filled(14, Offset.zero);
  final ZakioFxFrame _fx = ZakioFxFrame();

  static final Paint _floorShadow = Paint();

  // This frame's transforms, kept so a body point maps to the canvas with
  // no canvas query.
  double _sx = 1;
  double _sy = 1;
  double _lean = 0;
  Offset _shift = Offset.zero;
  double _tilt = 0;
  double _lift = 0;

  /// The design canvas fitted and centred in [size].
  static double scaleFor(Size size) => math.min(size.width / ZakioMetrics.width, size.height / ZakioMetrics.height);

  /// [floorShadow] and [glow] fit Zakio to the background he stands on —
  /// the widget takes them from the theme; a [glow] of alpha 0 means none.
  void paint(Canvas canvas, Size size, ZakioPose pose, {ZakioController? effects, Color floorShadow = ZakioPalette.floorShadow, Color glow = ZakioPalette.glow}) {
    final scale = scaleFor(size);
    canvas.save();
    canvas.translate((size.width - ZakioMetrics.width * scale) / 2, (size.height - ZakioMetrics.height * scale) / 2);
    canvas.scale(scale);
    _solve(pose);
    _paintFloor(canvas, pose, floorShadow, glow);
    _paintEffects(canvas, pose, effects, front: false);

    canvas.save();
    const g = ZakioMetrics.groundPoint;
    canvas.translate(_shift.dx, _shift.dy);
    canvas.rotate(_lean);
    canvas.scale(_sx, _sy);
    canvas.translate(-g.dx, -g.dy);
    final leftNear = _legLeft.depth >= _legRight.depth;
    final legNear = leftNear ? _legLeft : _legRight;
    final legFar = leftNear ? _legRight : _legLeft;
    final footNear = leftNear ? _footLeft : _footRight;
    final footFar = leftNear ? _footRight : _footLeft;
    _body
      ..paintBack(canvas, _armLeft, _armRight, legNear, legFar, footNear, footFar)
      ..paintTorso(canvas, _bodyView, legNear, legFar, footNear, footFar)
      ..paintFront(canvas, _bodyView, _armLeft, _armRight);
    canvas.save();
    _toHeadFrame(canvas);
    _head.paint(canvas, pose, _headView);
    canvas.restore();
    canvas.restore();

    _paintEffects(canvas, pose, effects, front: true);
    canvas.restore();
  }

  void _solve(ZakioPose pose) {
    final squash = pose.squash.clamp(-0.4, 0.4);
    _sy = 1 - squash;
    _sx = 1 + squash * 0.85;
    _lean = pose.lean;
    _shift = Offset(ZakioMetrics.centerX + pose.offsetX, ZakioMetrics.ground + pose.offsetY);
    _tilt = pose.headTilt;
    _lift = pose.headLift;
    _bodyView.setTurn(pose.turn);
    _headView.setTurn(pose.turn + pose.headTurn);
    final a = pose.armLeft;
    final b = pose.armRight;
    _rig
      ..solveArm(a.raise, a.swing, a.bend, a.reach, -1, _bodyView, _armLeft)
      ..solveArm(b.raise, b.swing, b.bend, b.reach, 1, _bodyView, _armRight)
      ..solveLeg(pose.legLeft.swing, pose.legLeft.spread, pose.legLeft.lift, -1, _bodyView, _legLeft)
      ..solveLeg(pose.legRight.swing, pose.legRight.spread, pose.legRight.lift, 1, _bodyView, _legRight)
      ..buildFoot(_footLeft, _legLeft, _bodyView, _footTilt(pose.legLeft), _footPoints)
      ..buildFoot(_footRight, _legRight, _bodyView, _footTilt(pose.legRight), _footPoints);
  }

  /// A lifted foot tips its toe toward where it is going (screen radians).
  double _footTilt(ZakioLegPose leg) => -_bodyView.sin * 0.5 * ZakioCurves.smooth(leg.lift / 10) * leg.swing.sign;

  void _toHeadFrame(Canvas canvas) {
    const n = ZakioRig.neck;
    canvas.translate(0, _lift);
    if (_tilt.abs() < 1e-4) return;
    canvas.translate(n.dx, n.dy);
    canvas.rotate(_tilt);
    canvas.translate(-n.dx, -n.dy);
  }

  void _paintFloor(Canvas canvas, ZakioPose pose, Color shadow, Color glow) {
    final lift = ZakioCurves.clamp01(-pose.offsetY / 120);
    final k = 1 - lift * 0.5;
    _floorShadow.color = shadow.withValues(alpha: shadow.a * (1 - lift * 0.6));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(ZakioMetrics.centerX + pose.offsetX * 0.8, ZakioMetrics.ground + 1),
        width: 124 * k * (1 + pose.squash * 0.4),
        height: 13 * k,
      ),
      _floorShadow,
    );
    // A soft back-light so the purple reads on a dark background.
    ZakioFx.softLight(canvas, glow.withValues(alpha: 1), Offset(ZakioMetrics.centerX + pose.offsetX, 150 + pose.offsetY), 132, 150, glow.a);
  }

  void _paintEffects(Canvas canvas, ZakioPose pose, ZakioController? effects, {required bool front}) {
    if (effects == null) return;
    _fx
      ..canvas = canvas
      ..pose = pose
      ..shoulderLeft = _toCanvas(_armLeft.root)
      ..shoulderRight = _toCanvas(_armRight.root)
      ..handLeft = _toCanvas(_armLeft.tip)
      ..handRight = _toCanvas(_armRight.tip)
      ..footLeft = _toCanvas(_legLeft.tip + const Offset(0, ZakioRig.legTipHalf))
      ..footRight = _toCanvas(_legRight.tip + const Offset(0, ZakioRig.legTipHalf))
      ..headTop = _toCanvas(_headPoint(_head.top));
    effects.forEachEffect(front ? _paintFront : _paintBehind);
  }

  void _paintBehind(ZakioMoveRun run) => run.move.paintBehind(_prepare(run));

  void _paintFront(ZakioMoveRun run) => run.move.paintFront(_prepare(run));

  ZakioFxFrame _prepare(ZakioMoveRun run) => _fx
    ..t = run.t
    ..weight = run.weight;

  Offset _headPoint(Offset p) {
    const n = ZakioRig.neck;
    final c = math.cos(_tilt);
    final s = math.sin(_tilt);
    final d = p - n;
    return n + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c + _lift);
  }

  /// A point in the body's frame → the design canvas, through exactly the
  /// transform [paint] applies.
  Offset _toCanvas(Offset p) {
    const g = ZakioMetrics.groundPoint;
    final dx = (p.dx - g.dx) * _sx;
    final dy = (p.dy - g.dy) * _sy;
    final c = math.cos(_lean);
    final s = math.sin(_lean);
    return _shift + Offset(dx * c - dy * s, dx * s + dy * c);
  }
}
