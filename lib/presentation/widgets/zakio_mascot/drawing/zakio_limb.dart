import 'dart:math' as math;
import 'dart:ui';

/// A solved arm or leg for one frame: a quadratic spine root → control → tip
/// whose half-width tapers from [rootHalf] to [tipHalf], with a round end.
/// Reused every frame (no allocation).
class ZakioLimb {
  Offset root = Offset.zero;
  Offset control = Offset.zero;
  Offset tip = Offset.zero;
  double rootHalf = 10;
  double tipHalf = 10;

  /// −1 = the viewer's left limb in the front view, +1 = the right one.
  double side = 1;

  /// How far toward the camera the limb is (< 0 = behind the body).
  double depth = 0;

  /// How much nearer the camera its end is than its root (> 0 = it points
  /// at the camera, like legs pulled up to sit).
  double forward = 0;

  final List<Offset> _ring = List.filled(_ringLength, Offset.zero);

  static const int _samples = 8;
  static const int _cap = 5;
  static const int _ringLength = 2 * (_samples + 1) + 2 * _cap;

  /// A point along the spine, t = 0 at the root, 1 at the tip.
  Offset at(double t) {
    final u = 1 - t;
    return root * (u * u) + control * (2 * u * t) + tip * (t * t);
  }

  Offset tangent(double t) {
    final d = (control - root) * (2 * (1 - t)) + (tip - control) * (2 * t);
    final length = d.distance;
    return length < 1e-6 ? const Offset(0, 1) : d / length;
  }

  /// Half-width along the limb: full for most of its length, narrowing at the end.
  double halfAt(double t) => tipHalf + (rootHalf - tipHalf) * (1 - t * t);

  /// The point on the limb's edge at [t], on the side facing the body's
  /// centre line [centerX] (where the logo draws the arm's crease).
  Offset innerEdge(double t, double centerX, [double inset = 0]) {
    final d = tangent(t);
    final normal = Offset(-d.dy, d.dx);
    final p = at(t);
    final towardCenter = (centerX - p.dx).sign * normal.dx >= 0 ? normal : -normal;
    return p + towardCenter * (halfAt(t) - inset);
  }

  /// The limb's smooth outline (both ends round) into [path].
  void buildOutline(Path path) {
    var k = 0;
    for (var i = 0; i <= _samples; i++) {
      final t = i / _samples;
      final d = tangent(t);
      _ring[k++] = at(t) + Offset(-d.dy, d.dx) * halfAt(t);
    }
    final tipDirection = tangent(1);
    final tipBase = math.atan2(tipDirection.dy, tipDirection.dx);
    for (var i = 1; i <= _cap; i++) {
      final a = tipBase + math.pi / 2 - math.pi * i / (_cap + 1);
      _ring[k++] = tip + Offset(math.cos(a), math.sin(a)) * tipHalf;
    }
    for (var i = _samples; i >= 0; i--) {
      final t = i / _samples;
      final d = tangent(t);
      _ring[k++] = at(t) - Offset(-d.dy, d.dx) * halfAt(t);
    }
    final rootDirection = tangent(0);
    final rootBase = math.atan2(-rootDirection.dy, -rootDirection.dx);
    for (var i = 1; i <= _cap; i++) {
      final a = rootBase + math.pi / 2 - math.pi * i / (_cap + 1);
      _ring[k++] = root + Offset(math.cos(a), math.sin(a)) * rootHalf;
    }
    path.reset();
    addSmoothClosed(path, _ring);
  }

  /// A closed Catmull-Rom curve through [points] — smooth everywhere, so a
  /// bent limb or a turned face never shows a corner.
  static void addSmoothClosed(Path path, List<Offset> points) {
    final n = points.length;
    path.moveTo(points[0].dx, points[0].dy);
    for (var i = 0; i < n; i++) {
      final p0 = points[(i - 1 + n) % n];
      final p1 = points[i];
      final p2 = points[(i + 1) % n];
      final p3 = points[(i + 2) % n];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    path.close();
  }
}
