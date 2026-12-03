import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_kit.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene_palette.dart';

typedef _C = ZakioCurves;

/// "Look how they grow!" — a parent's progress card: a child's name line,
/// bars growing one after another, a line climbing over them, and a gold
/// star popping on the corner. Zakio stands beside it, points at it, then
/// cheers when the star pops. The card resets and fills again each cycle.
final class ZakioProgressScene extends ZakioScene {
  const ZakioProgressScene();

  static const Offset _feet = Offset(90, 282);
  static const Rect _card = Rect.fromLTRB(166, 44, 342, 236);

  static const double _pointAt = 0.5;
  static const double _starAt = 2.7;
  static const double _cheerAt = 3;
  static const double _resetAt = 6;

  @override
  double get cycle => 7;

  @override
  double get posterTime => 3.05;

  @override
  List<ZakioCue> get cues => const [
    ZakioCue(_pointAt, ZakioMoves.pointRight, ZakioMoves.pointLeft),
    ZakioCue(_cheerAt, ZakioMoves.celebrate),
  ];

  @override
  Offset mascotFeet(double cycleT) => _feet;

  /// The bars: left edge, full height, face and lip.
  static const List<double> _barX = [186, 218, 250, 282];
  static const List<double> _barHeight = [36, 58, 48, 82];
  static const List<Color> _barFaces = [ZakioScenePalette.blue, ZakioScenePalette.purple, ZakioScenePalette.coral, ZakioScenePalette.gold];
  static const double _barWidth = 22;
  static const double _baseline = 214;

  /// The line's points, climbing.
  static const List<Offset> _line = [Offset(190, 156), Offset(222, 142), Offset(254, 146), Offset(286, 116), Offset(318, 98)];

  @override
  void paintBehind(ZakioSceneFrame f) {
    final c = f.cycleT;
    final enter = _C.easeOutBack(_C.seg(f.t, 0.1, 0.65), 1.2);
    final reset = _C.smooth(_C.seg(c, _resetAt, _resetAt + 0.6));
    ZakioSceneKit.floor(f, _feet + const Offset(0, 4), 72, 11);
    final canvas = f.canvas;
    canvas.save();
    canvas.translate(0, 26 * (1 - enter));
    final alpha = _C.clamp01(enter * 2);
    ZakioSceneKit.block(f, _card, 18, f.colors.surface, f.colors.border, depth: 7, alpha: alpha);
    _paintHeader(f, alpha);
    _paintBars(f, c, reset, alpha);
    _paintLine(f, c, reset, alpha);
    _paintStar(f, c, reset, alpha);
    canvas.restore();
  }

  /// A round avatar and two name lines — a child's card.
  static void _paintHeader(ZakioSceneFrame f, double alpha) {
    ZakioSceneKit.dot(f, Offset(_card.left + 26, _card.top + 28), 12, ZakioScenePalette.lavender, alpha: alpha);
    ZakioSceneKit.dot(f, Offset(_card.left + 26, _card.top + 25), 5, ZakioScenePalette.lavenderLip, alpha: alpha);
    final y = _card.top + 22;
    ZakioSceneKit.line(f, Offset(_card.left + 48, y), Offset(_card.left + 104, y), f.colors.border, 7, alpha: alpha);
    ZakioSceneKit.line(f, Offset(_card.left + 48, y + 13), Offset(_card.left + 82, y + 13), f.colors.border, 5, alpha: alpha);
  }

  static final Paint _paint = Paint();
  static final Path _path = Path();

  static void _paintBars(ZakioSceneFrame f, double c, double reset, double alpha) {
    ZakioSceneKit.line(f, Offset(_barX.first - 6, _baseline + 3), Offset(_barX.last + _barWidth + 6, _baseline + 3), f.colors.border, 3, alpha: alpha);
    for (var i = 0; i < _barX.length; i++) {
      final grow = _C.easeOutBack(_C.seg(c, 0.6 + 0.16 * i, 1.2 + 0.16 * i)) * (1 - reset);
      final height = _barHeight[i] * grow;
      if (height <= 0.5) continue;
      _paint.color = f.tint(_barFaces[i], alpha);
      f.canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(_barX[i], _baseline - height, _barWidth, height), topLeft: const Radius.circular(7), topRight: const Radius.circular(7)), _paint);
    }
  }

  /// The line draws itself point to point, a dot landing on each.
  static void _paintLine(ZakioSceneFrame f, double c, double reset, double alpha) {
    final drawn = _C.smooth(_C.seg(c, 1.3, 2.4)) * (_line.length - 1);
    final fade = alpha * (1 - reset);
    if (drawn <= 0 || fade <= 0.01) return;
    // The brand purple reads on the white card; the lavender on the night one.
    final ink = f.isDark ? ZakioScenePalette.lavenderLip : ZakioScenePalette.purpleLip;
    for (var i = 0; i < _line.length - 1; i++) {
      final part = _C.clamp01(drawn - i);
      if (part <= 0) break;
      final to = Offset.lerp(_line[i], _line[i + 1], part)!;
      ZakioSceneKit.line(f, _line[i], to, ink, 4.5, alpha: fade);
    }
    for (var i = 0; i < _line.length; i++) {
      final pop = _C.easeOutBack(_C.seg(drawn - i, -0.05, 0.25));
      ZakioSceneKit.dot(f, _line[i], 6 * pop, ink, alpha: fade);
      ZakioSceneKit.dot(f, _line[i], 2.6 * pop, f.colors.surface, alpha: fade);
    }
  }

  /// A gold star pops on the card's corner.
  static void _paintStar(ZakioSceneFrame f, double c, double reset, double alpha) {
    final pop = _C.easeOutBack(_C.seg(c, _starAt, _starAt + 0.35), 2.6) * (1 - reset);
    if (pop <= 0.01) return;
    final center = Offset(_card.right - 8, _card.top + 6);
    final wobble = 0.12 * math.sin(c * 3) * _C.smooth(_C.seg(c, _starAt + 0.35, _starAt + 0.8));
    ZakioSceneKit.star(f, center + const Offset(0, 3), 22 * pop, ZakioScenePalette.goldLip, rotation: wobble, alpha: alpha);
    ZakioSceneKit.star(f, center, 22 * pop, ZakioScenePalette.gold, rotation: wobble, alpha: alpha);
    ZakioSceneKit.dot(f, center + const Offset(-5, -6), 3 * pop, ZakioScenePalette.shine, alpha: 0.8 * alpha);
  }

  @override
  void paintFront(ZakioSceneFrame f) {
    final age = f.cycleT - _starAt - 0.05;
    const life = 0.7;
    if (age <= 0 || age >= life) return;
    final k = age / life;
    final center = Offset(_card.right - 8, _card.top + 6);
    for (var i = 0; i < 7; i++) {
      final a = math.pi * 0.55 + i * math.pi * 1.3 / 6;
      final at = center + Offset(math.cos(a), math.sin(a)) * (26 + 30 * _C.easeOutCubic(k));
      final pop = _C.easeOutBack(_C.seg(k, 0, 0.3)) * (1 - _C.smooth(_C.seg(k, 0.5, 1)));
      _paint.color = f.tint(i.isEven ? ZakioScenePalette.gold : ZakioScenePalette.lavenderLip);
      ZakioFx.sparkle(_path, at, (i.isEven ? 8 : 6) * pop, k * 2);
      f.canvas.drawPath(_path, _paint);
    }
  }
}
