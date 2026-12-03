import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_kit.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_palette.dart';

typedef _C = ZakioCurves;

/// "It clicks!" — four chunky puzzle pieces in the brand's colours fly in
/// from the corners while Zakio thinks, and snap together over his head on
/// his "aha!": a burst of twinkles, a warm glow and little idea rays; then
/// they drift apart and it starts again. Logic shapes float behind.
final class ZakioPuzzleScene extends ZakioScene {
  const ZakioPuzzleScene();

  static const Offset _feet = Offset(ZakioSceneMetrics.centerX, 286);

  /// The finished square: its centre and one piece's size.
  static const Offset _center = Offset(ZakioSceneMetrics.centerX, 72);
  static const double _cell = 46;

  /// When the pieces snap together — Zakio's "aha!" lands on it.
  static const double _snapAt = _thinkAt + ZakioThink.ahaAt;
  static const double _thinkAt = 0.3;

  @override
  double get cycle => 7;

  @override
  double get posterTime => 3;

  @override
  List<ZakioCue> get cues => const [ZakioCue(_thinkAt, ZakioMoves.think)];

  @override
  Offset mascotFeet(double cycleT) => _feet;

  static const List<Color> _faces = [ZakioScenePalette.purple, ZakioScenePalette.blue, ZakioScenePalette.gold, ZakioScenePalette.coral];
  static const List<Color> _lips = [ZakioScenePalette.purpleLip, ZakioScenePalette.blueLip, ZakioScenePalette.goldLip, ZakioScenePalette.coralLip];

  /// Each piece's cell in the square (−1 / +1 per axis) and where it flies
  /// in from.
  static const List<Offset> _cells = [Offset(-1, -1), Offset(1, -1), Offset(-1, 1), Offset(1, 1)];
  static const List<Offset> _from = [Offset(-40, -30), Offset(400, -20), Offset(-40, 230), Offset(400, 220)];

  /// The four pieces at unit size: each fits its neighbours (a knob where
  /// the other has a hole). Built once.
  static final List<Path> _pieces = [
    _piece(right: 1, bottom: 1),
    _piece(left: -1, bottom: 1),
    _piece(top: -1, right: 1),
    _piece(top: -1, left: -1),
  ];

  @override
  void paintBehind(ZakioSceneFrame f) {
    final c = f.cycleT;
    ZakioSceneKit.floor(f, _feet + const Offset(0, 4), 96, 13);
    _paintShapes(f);
    final glow = _assembled(c);
    ZakioFx.softLight(f.canvas, ZakioScenePalette.gold, _center, 108, 96, glow * (f.isDark ? 0.22 : 0.45) * f.opacity);
    _paintRays(f, glow);
    // Every lip first, then every face: the finished square reads as one
    // chunky slab, its seams told apart by colour only.
    for (final lip in [true, false]) {
      for (var i = 0; i < _pieces.length; i++) {
        _paintPiece(f, i, c, lip: lip);
      }
    }
  }

  @override
  void paintFront(ZakioSceneFrame f) => _paintBurst(f, f.cycleT - _snapAt);

  /// 0 → 1 while the square is whole.
  static double _assembled(double c) => _C.smooth(_C.seg(c, _snapAt - 0.05, _snapAt + 0.3)) * (1 - _C.smooth(_C.seg(c, 5, 5.5)));

  static void _paintPiece(ZakioSceneFrame f, int i, double c, {required bool lip}) {
    final fly = _C.easeOutCubic(_C.seg(c, 0.15 + 0.12 * i, 1.05 + 0.12 * i));
    final apart = _C.smooth(_C.seg(c, 5.2, 6.2));
    final alpha = _C.clamp01(fly * 3) * (1 - apart);
    if (alpha <= 0.01) return;
    final gap = 16 * (1 - _C.easeOutBack(_C.seg(c, _snapAt - 0.2, _snapAt), 2.2)) + 34 * apart;
    final home = _center + _cells[i] * (_cell / 2 + gap);
    final at = Offset.lerp(_from[i], home, fly)! + Offset(0, 3 * math.sin(c * 2.2) * _assembled(c));
    final spin = (i.isEven ? 1.2 : -1.2) * (1 - fly) + (i.isEven ? -0.4 : 0.4) * apart;
    final scale = (0.55 + 0.45 * fly) * (1 - 0.3 * apart);
    final canvas = f.canvas;
    canvas.save();
    canvas.translate(at.dx, at.dy + (lip ? 5 : 0));
    canvas.rotate(spin);
    canvas.scale(_cell * scale);
    canvas.translate(-0.5, -0.5);
    _paint.color = f.tint(lip ? _lips[i] : _faces[i], alpha);
    canvas.drawPath(_pieces[i], _paint);
    canvas.restore();
  }

  /// Little idea rays round the finished square (none toward Zakio below).
  static void _paintRays(ZakioSceneFrame f, double glow) {
    if (glow <= 0.01) return;
    final pulse = 0.5 + 0.5 * math.sin(f.cycleT * 4);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      final dir = Offset(math.cos(a), math.sin(a));
      // None point down at Zakio's antennae.
      if (dir.dy > 0.5) continue;
      final from = 72 + 4 * pulse;
      ZakioSceneKit.line(f, _center + dir * from, _center + dir * (from + 10 * glow), ZakioScenePalette.gold, 4, alpha: glow);
    }
  }

  /// Twinkles burst out of the square as it clicks.
  static void _paintBurst(ZakioSceneFrame f, double age) {
    const life = 0.75;
    if (age <= 0 || age >= life) return;
    final k = age / life;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + 0.3 * ZakioFx.hash(i, 2);
      final c = _center + Offset(math.cos(a), math.sin(a)) * (52 + 46 * _C.easeOutCubic(k));
      final pop = _C.easeOutBack(_C.seg(k, 0, 0.3)) * (1 - _C.smooth(_C.seg(k, 0.5, 1)));
      _paint.color = f.tint(i.isEven ? ZakioScenePalette.gold : ZakioScenePalette.lavenderLip);
      ZakioFx.sparkle(_path, c, (i.isEven ? 9 : 6.5) * pop, k * 2);
      f.canvas.drawPath(_path, _paint);
    }
  }

  /// Soft logic shapes — a ring, a triangle, a square, a plus — drifting behind.
  static void _paintShapes(ZakioSceneFrame f) {
    final t = f.t;
    final color = f.isDark ? f.colors.border : ZakioScenePalette.lavender;
    final show = _C.smooth(_C.seg(t, 0, 0.8));
    const spots = [Offset(52, 150), Offset(312, 168), Offset(66, 238), Offset(300, 252)];
    for (var i = 0; i < spots.length; i++) {
      final c = spots[i] + Offset(4 * math.sin(t * 0.7 + i), 6 * math.sin(t * 0.9 + i * 1.3));
      final spin = 0.3 * math.sin(t * 0.5 + i);
      _shape(f, i, c, spin, color, show);
    }
  }

  static void _shape(ZakioSceneFrame f, int kind, Offset c, double spin, Color color, double alpha) {
    final canvas = f.canvas;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(spin);
    _paint.color = f.tint(color, alpha);
    switch (kind) {
      case 0:
        _stroke
          ..color = f.tint(color, alpha)
          ..strokeWidth = 5;
        canvas.drawCircle(Offset.zero, 11, _stroke);
      case 1:
        _path
          ..reset()
          ..moveTo(0, -13)
          ..lineTo(12, 9)
          ..lineTo(-12, 9)
          ..close();
        canvas.drawPath(_path, _paint);
      case 2:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 20, height: 20), const Radius.circular(5)), _paint);
      default:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 22, height: 7), const Radius.circular(3.5)), _paint);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 7, height: 22), const Radius.circular(3.5)), _paint);
    }
    canvas.restore();
  }

  static final Paint _paint = Paint();
  static final Paint _stroke = Paint()..style = PaintingStyle.stroke;
  static final Path _path = Path();

  // ─────────────────────────── piece shapes ───────────────────────────

  /// A unit square traced clockwise; each side is flat (0), has a knob (+1)
  /// or a hole (−1).
  static Path _piece({double top = 0, double right = 0, double bottom = 0, double left = 0}) {
    final path = Path()..moveTo(0, 0);
    _edge(path, Offset.zero, const Offset(1, 0), top);
    _edge(path, const Offset(1, 0), const Offset(1, 1), right);
    _edge(path, const Offset(1, 1), const Offset(0, 1), bottom);
    _edge(path, const Offset(0, 1), Offset.zero, left);
    return path..close();
  }

  /// One side from [a] to [b], with a round knob pushed out ([kind] +1) or
  /// in (−1) at its middle — the same shape both ways, so neighbours fit.
  static void _edge(Path path, Offset a, Offset b, double kind) {
    if (kind == 0) {
      path.lineTo(b.dx, b.dy);
      return;
    }
    final d = b - a;
    final n = Offset(d.dy, -d.dx) * kind;
    Offset at(double along, double out) => a + d * along + n * out;
    final neckIn = at(0.36, 0);
    final c1 = at(0.42, 0.08);
    final c2 = at(0.28, 0.27);
    final top = at(0.5, 0.27);
    final c3 = at(0.72, 0.27);
    final c4 = at(0.58, 0.08);
    final neckOut = at(0.64, 0);
    path
      ..lineTo(neckIn.dx, neckIn.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, top.dx, top.dy)
      ..cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, neckOut.dx, neckOut.dy)
      ..lineTo(b.dx, b.dy);
  }
}
