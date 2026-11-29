import 'dart:math' as math;
import 'dart:ui';

/// A round body part seen as a surface of revolution about the vertical
/// centre line: its front-view outline gives its radius at every height.
/// This is what lets Zakio turn: the outline stays the same at any turn
/// (a round head looks round from every side), while what is drawn ON it
/// (eyes, face, badge) slides round the surface and foreshortens.
///
/// Built once from the part's outline, never per frame.
class ZakioLathe {
  ZakioLathe(Path outline, double centerX) : _centerX = centerX {
    final bounds = outline.getBounds();
    _top = bounds.top;
    final rows = (bounds.height / _step).ceil() + 1;
    _radius = List.filled(rows, 0);
    for (final metric in outline.computeMetrics()) {
      final samples = (metric.length * 2).ceil();
      for (var i = 0; i <= samples; i++) {
        final p = metric.getTangentForOffset(metric.length * i / samples)!.position;
        final row = ((p.dy - _top) / _step).round().clamp(0, rows - 1);
        _radius[row] = math.max(_radius[row], (p.dx - centerX).abs());
      }
    }
  }

  static const double _step = 1;
  final double _centerX;
  late final double _top;
  late final List<double> _radius;

  /// Half the outline's width at height [y].
  double radiusAt(double y) {
    final x = ((y - _top) / _step).clamp(0.0, _radius.length - 1.0);
    final i = x.floor();
    if (i >= _radius.length - 1) return _radius.last;
    return _radius[i] + (_radius[i + 1] - _radius[i]) * (x - i);
  }

  /// A point drawn on the front of the surface ([p] in the front view) seen
  /// with the part turned by [view]: the screen point, and in
  /// [ZakioView.depth] how far toward the camera it is (< 0 = round the
  /// back).
  ///
  /// A point turned further round than [limit] (radians from facing the
  /// camera) stops there, so a shape wraps round the surface instead of
  /// folding back. The face uses a limit short of the edge: it sits inside
  /// the hood, so from the side the hood's rim still frames it.
  Offset project(Offset p, ZakioView view, {double limit = math.pi / 2}) {
    if (view.isFront) {
      view.depth = math.sqrt(math.max(0, _sq(radiusAt(p.dy)) - _sq(p.dx - _centerX)));
      return p;
    }
    final r = radiusAt(p.dy);
    final x = (p.dx - _centerX).clamp(-r, r);
    final z = math.sqrt(math.max(0, r * r - x * x));
    final depth = z * view.cos - x * view.sin;
    var turnedX = x * view.cos + z * view.sin;
    view.depth = depth;
    if (r > 0 && math.atan2(turnedX.abs(), depth) > limit) turnedX = turnedX.sign * r * math.sin(limit);
    return Offset(_centerX + turnedX, p.dy);
  }

  /// How much a small mark at [p] is squeezed sideways when turned (1 =
  /// facing the camera, 0 = edge-on, < 0 = hidden round the back).
  double squeeze(Offset p, ZakioView view) {
    final r = radiusAt(p.dy);
    if (r <= 0) return 0;
    project(p, view);
    return view.depth / r;
  }

  static double _sq(double v) => v * v;
}

/// One part's turn for this frame (sine and cosine computed once), plus the
/// depth of the last point projected through it. Reused every frame.
class ZakioView {
  double sin = 0;
  double cos = 1;

  /// Written by [ZakioLathe.project] and [turnPoint].
  double depth = 0;

  bool get isFront => sin == 0;

  void setTurn(double turn) {
    if (turn.abs() < 1e-4) {
      sin = 0;
      cos = 1;
      return;
    }
    sin = math.sin(turn);
    cos = math.cos(turn);
  }

  /// A point in the body's 3D frame (x right, y down, z toward the camera
  /// in the front view, all relative to [centerX]) seen turned: screen
  /// point; its depth lands in [depth].
  Offset turnPoint(double x, double y, double z, double centerX) {
    depth = z * cos - x * sin;
    return Offset(centerX + x * cos + z * sin, y);
  }
}
