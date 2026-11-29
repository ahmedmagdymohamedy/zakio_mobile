import 'dart:math' as math;

/// Small, allocation-free maths for Zakio's animations.
///
/// Everything is a pure function of its inputs, so a move looks the same on
/// every device and at every frame rate.
abstract final class ZakioCurves {
  static double clamp01(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);

  static double lerp(double a, double b, double t) => a + (b - a) * t;

  /// Progress of [p] inside the window [a, b], clamped to 0…1.
  static double seg(double p, double a, double b) => b <= a ? (p >= b ? 1 : 0) : clamp01((p - a) / (b - a));

  static double smooth(double x) {
    final t = clamp01(x);
    return t * t * (3 - 2 * t);
  }

  static double easeOutCubic(double x) {
    final t = 1 - clamp01(x);
    return 1 - t * t * t;
  }

  static double easeInCubic(double x) {
    final t = clamp01(x);
    return t * t * t;
  }

  static double easeInOutSine(double x) => -(math.cos(math.pi * clamp01(x)) - 1) / 2;

  /// Overshoots past 1 then settles — the "pop" of a cartoon pose.
  static double easeOutBack(double x, [double overshoot = 1.70158]) {
    final t = clamp01(x) - 1;
    return 1 + (overshoot + 1) * t * t * t + overshoot * t * t;
  }

  /// 0 → 1 → 0 over [a, b] (half a sine): a beat that starts and ends at rest.
  static double bump(double p, double a, double b) {
    if (p <= a || p >= b) return 0;
    return math.sin(math.pi * (p - a) / (b - a));
  }

  /// A jump arc: 0 at the edges, 1 in the middle of [a, b].
  static double hop(double p, double a, double b) {
    if (p <= a || p >= b) return 0;
    final t = (p - a) / (b - a);
    return 4 * t * (1 - t);
  }

  /// Fades a move in over [fadeIn] and out from [fadeOut] (progress units),
  /// so every one-shot move starts and ends exactly at rest.
  static double envelope(double p, double fadeIn, double fadeOut) {
    if (p <= 0 || p >= 1) return 0;
    if (p < fadeIn) return smooth(p / fadeIn);
    if (p > fadeOut) return smooth((1 - p) / (1 - fadeOut));
    return 1;
  }

  static double wave(double seconds, double hertz, [double phase = 0]) => math.sin(2 * math.pi * hertz * seconds + phase);
}

/// A damped spring — the follow-through engine. Arms, lean, the antennae and
/// the jelly "jiggle" run through one, so a pose change overshoots a little
/// and settles instead of stopping dead.
///
/// [omega] is the stiffness as an angular frequency (rad/s), [zeta] the
/// damping ratio (< 1 overshoots, 1 = no overshoot).
class ZakioSpring {
  ZakioSpring({
    required this.omega,
    required this.zeta,
    double value = 0,
  }) : value = value,
       _target = value;

  final double omega;
  final double zeta;
  double value;
  double velocity = 0;
  double _target;

  /// Largest integration step: keeps stiff springs stable when a frame is long.
  static const double _maxStep = 1 / 240;

  void step(double target, double dt) {
    _target = target;
    var remaining = dt;
    while (remaining > 0) {
      final h = remaining > _maxStep ? _maxStep : remaining;
      final accel = -omega * omega * (value - target) - 2 * zeta * omega * velocity;
      velocity += accel * h;
      value += velocity * h;
      remaining -= h;
    }
  }

  /// An instant push (a landing). [amount] is roughly the peak displacement.
  void kick(double amount) => velocity += amount * omega;

  bool get isSettled => (value - _target).abs() < 0.0015 && velocity.abs() < 0.01;
}
