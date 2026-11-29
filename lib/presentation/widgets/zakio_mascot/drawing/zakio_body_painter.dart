import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_limb.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';

/// Draws the body in the body's frame: the far arm and the legs behind the
/// torso → the torso → legs pulled up toward the camera (sitting) → the
/// chest badge, always on top → the near arms.
///
/// Facing the camera, the parts melt into the logo's one silhouette; only
/// the logo's crease marks each arm. Same-colour parts are told apart the
/// way the logo does it — by the darker purple: a part round the far side
/// is drawn in it, and a near arm over the body gets a thin edge in it as
/// Zakio turns.
class ZakioBodyPainter {
  final ZakioRig _rig = ZakioRig.instance;

  static final Paint _hood = Paint()..color = ZakioPalette.hood;
  static final Paint _far = Paint();
  static final Color _farTone = Color.lerp(ZakioPalette.hood, ZakioPalette.hoodShade, 0.55)!;
  static final Paint _shade = Paint()..color = ZakioPalette.hoodShade;
  static final Paint _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4;
  static final Paint _sole = Paint();
  static final Paint _badge = Paint()..color = ZakioPalette.face;
  static final Paint _letter = Paint()..color = ZakioPalette.iris;
  static final Paint _letterEdge = Paint()
    ..color = ZakioPalette.iris
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeJoin = StrokeJoin.round;

  final Path _path = Path();
  final Path _badgePath = Path();
  final Path _letterPath = Path();
  final List<Offset> _badgePoints = List.filled(28, Offset.zero);
  final List<Offset> _letterPoints = List.filled(10, Offset.zero);

  /// A limb further back than this is round the far side of the body.
  static const double _farDepth = -6;

  /// A leg pointing at the camera more than this (sitting, knees up) is
  /// drawn in front of the torso; a walking leg never is. Its edge and sole
  /// fade in over the next [_soleFade] units, so the switch never shows.
  static const double _towardCamera = 22;
  static const double _soleFade = 7;

  /// An arm reaching toward the camera more than this starts to get its edge.
  static const double _armReach = 10;

  /// The far arm and the legs that stay behind the torso.
  void paintBack(Canvas canvas, ZakioLimb armLeft, ZakioLimb armRight, ZakioLimb legNear, ZakioLimb legFar, Path footNear, Path footFar) {
    if (armLeft.depth < _farDepth) _paintArm(canvas, armLeft, front: false, turned: 0);
    if (armRight.depth < _farDepth) _paintArm(canvas, armRight, front: false, turned: 0);
    if (legFar.forward <= _towardCamera) _paintLeg(canvas, legFar, footFar, legNear.depth - legFar.depth - 2);
    if (legNear.forward <= _towardCamera) _paintLeg(canvas, legNear, footNear, 0);
  }

  /// The torso, the legs pulled up toward the camera (sitting) and the
  /// badge — on top of them, so the legs coming forward never cut it.
  void paintTorso(Canvas canvas, ZakioView view, ZakioLimb legNear, ZakioLimb legFar, Path footNear, Path footFar) {
    canvas.drawPath(_rig.torso, _hood);
    if (legFar.forward > _towardCamera) _paintKnee(canvas, legFar, footFar);
    if (legNear.forward > _towardCamera) _paintKnee(canvas, legNear, footNear);
    _paintBadge(canvas, view);
  }

  /// The arms in front of the torso.
  void paintFront(Canvas canvas, ZakioView view, ZakioLimb armLeft, ZakioLimb armRight) {
    final turned = (view.sin.abs() / 0.5).clamp(0.0, 1.0);
    if (armLeft.depth >= _farDepth) _paintArm(canvas, armLeft, front: true, turned: turned);
    if (armRight.depth >= _farDepth) _paintArm(canvas, armRight, front: true, turned: turned);
  }

  /// [turned] 0…1 fades in a thin edge round a near arm lying over the
  /// body, which the turned view needs and the logo's front view doesn't.
  /// An arm reaching toward the camera (a hand on a knee) gets the edge all
  /// round, so it never melts into what it lies on.
  void _paintArm(Canvas canvas, ZakioLimb arm, {required bool front, required double turned}) {
    arm.buildOutline(_path);
    final reaching = ((arm.forward - _armReach) / 10).clamp(0.0, 1.0);
    if (front && reaching > 0.02) {
      _edge.color = ZakioPalette.hoodShade.withValues(alpha: reaching);
      canvas.drawPath(_path, _edge);
    }
    if (front) {
      canvas.save();
      canvas.clipPath(_rig.torso);
      if (turned > 0.02) {
        _edge.color = ZakioPalette.hoodShade.withValues(alpha: turned);
        canvas.drawPath(_path, _edge);
      }
      // The logo's crease: the arm's hard shadow toward the body's middle,
      // from below the shoulder down.
      canvas.clipRect(const Rect.fromLTRB(-1000, ZakioRig.creaseTop, 1000, 1000));
      canvas.translate(-arm.side * 2.6, 1.8);
      canvas.drawPath(_path, _shade);
      canvas.restore();
    }
    canvas.drawPath(_path, front ? _hood : _farPaint(-arm.depth - 6));
  }

  /// The far tone fades in as a limb goes round the back, so it never snaps.
  static Paint _farPaint(double behind) {
    _far.color = Color.lerp(ZakioPalette.hood, _farTone, (behind / 12).clamp(0.0, 1.0))!;
    return _far;
  }

  /// A leg pulled up toward the camera: over the same-colour body it needs a
  /// soft edge, and its foot shows its sole — both fading in with how far
  /// it points at the camera.
  void _paintKnee(Canvas canvas, ZakioLimb leg, Path foot) {
    final toward = ((leg.forward - _towardCamera) / _soleFade).clamp(0.0, 1.0);
    leg.buildOutline(_path);
    _edge.color = ZakioPalette.hoodShade.withValues(alpha: toward);
    canvas.drawPath(_path, _edge);
    canvas.drawPath(foot, _edge);
    canvas.drawPath(_path, _hood);
    canvas.drawPath(foot, _hood);
    _sole.color = ZakioPalette.hoodShade.withValues(alpha: 0.85 * toward);
    canvas.drawOval(Rect.fromCenter(center: leg.tip + const Offset(0, 1.5), width: ZakioRig.legTipHalf * 1.35, height: ZakioRig.legTipHalf * 1.1), _sole);
  }

  /// A leg and its round foot; [behind] darkens it round the far side.
  void _paintLeg(Canvas canvas, ZakioLimb leg, Path foot, double behind) {
    final paint = behind > 0 ? _farPaint(behind) : _hood;
    leg.buildOutline(_path);
    canvas.drawPath(_path, paint);
    canvas.drawPath(foot, paint);
  }

  void _paintBadge(Canvas canvas, ZakioView view) {
    final lathe = _rig.torsoLathe;
    if (view.isFront) {
      canvas.drawCircle(ZakioRig.badgeCenter, ZakioRig.badgeRadius, _badge);
      _letterPath
        ..reset()
        ..addPolygon(_rig.letterPoints, true);
    } else {
      if (lathe.squeeze(ZakioRig.badgeCenter, view) < 0.05) return;
      _turn(lathe, view, _rig.badgePoints, _badgePoints, ZakioRig.badgeLimit);
      _badgePath.reset();
      ZakioLimb.addSmoothClosed(_badgePath, _badgePoints);
      canvas.drawPath(_badgePath, _badge);
      _turn(lathe, view, _rig.letterPoints, _letterPoints, ZakioRig.badgeLimit);
      _letterPath
        ..reset()
        ..addPolygon(_letterPoints, true);
    }
    canvas.drawPath(_letterPath, _letter);
    canvas.drawPath(_letterPath, _letterEdge);
  }

  static void _turn(ZakioLathe lathe, ZakioView view, List<Offset> from, List<Offset> to, double limit) {
    for (var i = 0; i < from.length; i++) {
      to[i] = lathe.project(from[i], view, limit: limit);
    }
  }
}
