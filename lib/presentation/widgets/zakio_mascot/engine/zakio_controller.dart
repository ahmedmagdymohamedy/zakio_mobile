import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';

/// How alive an idle Zakio is — the performance knob.
enum ZakioLife {
  /// Breathing, antenna sway, glances, blinks: a ticker every frame.
  full,

  /// Blinks and moves only. Between them the ticker STOPS and a timer wakes
  /// it for the next blink — for small or repeated mascots. Also used when
  /// the device asks for reduced motion.
  lite,

  /// No idle motion at all; it only moves while a move plays.
  still,
}

/// The brain of one Zakio: turns time and the moves you play into a [pose]
/// every frame. One controller drives one `ZakioMascot`.
///
/// Layers, in order: idle (breath, sway, glances) → the loop (walk) → the
/// one-shot (wave) → a short blend out of an interrupted move → blinks →
/// springs. Springs add the follow-through: arms, lean, turn, gaze, the
/// jelly squash, and the antennae, which bob after every move for free.
class ZakioController extends ChangeNotifier {
  ZakioController({int? seed, this.timeScale = 1}) : _random = math.Random(seed) {
    _nextBlink = _randomBetween(0.8, 3);
    _nextGlance = _randomBetween(1.5, 3.5);
    _solve(0);
  }

  final math.Random _random;

  /// 1 = real time; the mascot lab uses 0.25 to study a move.
  double timeScale;

  /// The pose for this frame — read by the painter.
  final ZakioPose pose = ZakioPose();

  ZakioLife life = ZakioLife.full;

  /// A loop is playing and has not been asked to stop.
  bool get isLooping => _loop != null && !_loop!.stopping;

  // ── internal state ──────────────────────────────────────────────────
  double _time = 0;
  final ZakioPose _target = ZakioPose();
  final ZakioPose _carry = ZakioPose();
  double _carryLeft = 0;
  static const double _carrySeconds = 0.22;

  ZakioMoveRun? _loop;
  ZakioMoveRun? _oneShot;
  final List<ZakioMoveRun> _tails = [];
  final ZakioMoveFrame _frame = ZakioMoveFrame();

  double _nextBlink = 0;
  double _blinkT = -1;
  bool _doubleBlink = false;
  bool _secondBlink = false;

  double _nextGlance = 0;
  double _glanceX = 0;
  double _glanceY = 0;

  double _headX = 0;
  double _headY = 0;
  double _previousTurn = 0;
  double _travelY = 0;

  final ZakioSpring _raiseLeft = ZakioSpring(omega: 30, zeta: 0.5);
  final ZakioSpring _raiseRight = ZakioSpring(omega: 30, zeta: 0.5);
  final ZakioSpring _swingLeft = ZakioSpring(omega: 30, zeta: 0.55);
  final ZakioSpring _swingRight = ZakioSpring(omega: 30, zeta: 0.55);
  final ZakioSpring _lean = ZakioSpring(omega: 13, zeta: 0.5);
  final ZakioSpring _turn = ZakioSpring(omega: 16, zeta: 0.75);
  final ZakioSpring _jiggle = ZakioSpring(omega: 26, zeta: 0.28);
  final ZakioSpring _lookX = ZakioSpring(omega: 38, zeta: 0.95);
  final ZakioSpring _lookY = ZakioSpring(omega: 38, zeta: 0.95, value: 0.35);

  /// The antennae: soft and bouncy, so they trail every move. Kept well
  /// below the walk's bounce (≈ 15 rad/s), or a walk would make them flap.
  final ZakioSpring _antennaLeft = ZakioSpring(omega: 11, zeta: 0.3);
  final ZakioSpring _antennaRight = ZakioSpring(omega: 11, zeta: 0.3);

  VoidCallback? _wake;

  // ── public API ──────────────────────────────────────────────────────

  /// Plays a one-shot [move] now, on top of any loop. A one-shot already
  /// playing is replaced, with a short blend so the figure never jumps.
  void play(ZakioMove move) {
    assert(!move.loops, 'Use loop() for a looping move.');
    if (_oneShot != null) _beginCarry();
    _retire(_oneShot);
    _oneShot = ZakioMoveRun(move)..weight = 1;
    _wake?.call();
  }

  /// Starts a looping [move] (walk). A loop already playing blends into it.
  void loop(ZakioMove move) {
    assert(move.loops, 'Use play() for a one-shot move.');
    final current = _loop;
    if (current != null && current.move == move) {
      current.stopping = false;
      _wake?.call();
      return;
    }
    final run = ZakioMoveRun(move);
    if (current != null) {
      _beginCarry();
      _retire(current);
      run.weight = 1;
    }
    _loop = run;
    _wake?.call();
  }

  /// Ends the playing loop: it blends back to rest over its blend time.
  void stop() {
    _loop?.stopping = true;
    _wake?.call();
  }

  void blink() {
    _blinkT = 0;
    _wake?.call();
  }

  /// Visits every move whose effects are drawn this frame, oldest first.
  void forEachEffect(void Function(ZakioMoveRun run) visit) {
    for (var i = 0; i < _tails.length; i++) {
      visit(_tails[i]);
    }
    final loop = _loop;
    if (loop != null) visit(loop);
    final oneShot = _oneShot;
    if (oneShot != null) visit(oneShot);
  }

  // ── driven by ZakioMascot ───────────────────────────────────────────

  /// The widget registers how to restart its ticker after sleeping.
  void attachWake(VoidCallback? wake) => _wake = wake;

  /// Moves the clock by [seconds] of real time and solves the pose.
  void advance(double seconds) {
    _solve(math.min(seconds, 0.05) * timeScale);
    notifyListeners();
  }

  /// Time that passed while the ticker slept: count it down without
  /// animating, so the next blink is not postponed.
  void skip(Duration slept) {
    final s = slept.inMicroseconds / 1e6 * timeScale;
    _time += s;
    _nextBlink -= s;
    _nextGlance -= s;
  }

  /// Nothing would move if the ticker stopped now.
  bool get canSleep =>
      life != ZakioLife.full &&
      _loop == null &&
      _oneShot == null &&
      _tails.isEmpty &&
      _carryLeft <= 0 &&
      _blinkT < 0 &&
      _raiseLeft.isSettled &&
      _raiseRight.isSettled &&
      _swingLeft.isSettled &&
      _swingRight.isSettled &&
      _lean.isSettled &&
      _turn.isSettled &&
      _jiggle.isSettled &&
      _lookX.isSettled &&
      _lookY.isSettled &&
      _antennaLeft.isSettled &&
      _antennaRight.isSettled;

  /// When a sleeping [ZakioLife.lite] figure must wake for its next blink;
  /// null = sleep until something is played.
  Duration? get nextWake {
    if (life != ZakioLife.lite || timeScale <= 0) return null;
    final s = math.max(0.0, _nextBlink) / timeScale;
    return Duration(microseconds: (s * 1e6).round());
  }

  // ── the solve ───────────────────────────────────────────────────────

  double _randomBetween(double a, double b) => a + _random.nextDouble() * (b - a);

  void _beginCarry() {
    _carry.setFrom(_target);
    _carryLeft = _carrySeconds;
  }

  /// A move that ended or was replaced keeps drawing its effects for its tail.
  void _retire(ZakioMoveRun? run) {
    if (run == null || run.move.fxTail <= 0) return;
    run.tailLeft = run.move.fxTail;
    _tails.add(run);
  }

  void _solve(double dt) {
    _time += dt;
    final b = _target
      ..resetBody()
      ..clock = _time;
    b.face.reset();
    if (life == ZakioLife.full) {
      _idle(b, _time);
      _glance(b, dt);
    }
    _runLoop(b, dt);
    _runOneShot(b, dt);
    _runTails(dt);
    if (_carryLeft > 0) {
      _carryLeft -= dt;
      b.blendFrom(_carry, ZakioCurves.smooth(1 - _carryLeft / _carrySeconds));
    }
    _blink(b, dt);
    _springs(b, dt);
  }

  void _runLoop(ZakioPose b, double dt) {
    final run = _loop;
    if (run == null) return;
    final step = dt / run.move.blendSeconds;
    run.weight = ZakioCurves.clamp01(run.weight + (run.stopping ? -step : step));
    _applyMove(run, b, dt, 0);
    if (run.stopping && run.weight <= 0) {
      _retire(run);
      _loop = null;
    }
  }

  void _runOneShot(ZakioPose b, double dt) {
    final run = _oneShot;
    if (run == null) return;
    final seconds = run.move.seconds ?? 0;
    _applyMove(run, b, dt, ZakioCurves.clamp01((run.t + dt) / seconds));
    if (run.t >= seconds) {
      _retire(run);
      _oneShot = null;
    }
  }

  void _applyMove(ZakioMoveRun run, ZakioPose b, double dt, double progress) {
    _frame
      ..body = b
      ..previousT = run.t
      ..t = run.t + dt
      ..p = progress
      ..weight = run.weight
      ..faceWeight = 0
      ..jiggle = 0;
    _frame.face.setFrom(b.face);
    run.move.apply(_frame);
    b.face.blendTowards(_frame.face, ZakioCurves.clamp01(_frame.faceWeight));
    // A tear rolls on its own clock — blended, it would roll back up.
    b.face.tear = _frame.face.tear;
    if (_frame.jiggle != 0) {
      _jiggle.kick(_frame.jiggle);
      _antennaLeft.kick(-_frame.jiggle * 1.6);
      _antennaRight.kick(_frame.jiggle * 1.6);
    }
    run.t += dt;
  }

  void _runTails(double dt) {
    for (var i = _tails.length - 1; i >= 0; i--) {
      final run = _tails[i]
        ..t += dt
        ..tailLeft -= dt;
      if (run.tailLeft <= 0) _tails.removeAt(i);
    }
  }

  /// Breathing, a slow sway of the arms and head.
  void _idle(ZakioPose b, double t) {
    final breath = math.sin(2 * math.pi * t / 3.1);
    b.squash += 0.014 * breath;
    b.headLift += 0.8 * math.sin(2 * math.pi * t / 3.1 - 0.9);
    final sway = 0.03 * math.sin(2 * math.pi * t / 3.1 - 0.8);
    b.armLeft.raise += sway;
    b.armRight.raise += sway;
    b.headTilt += 0.018 * math.sin(2 * math.pi * t / 5.3);
  }

  /// Idle glances: the eyes wander now and then and come back.
  void _glance(ZakioPose b, double dt) {
    _nextGlance -= dt;
    if (_nextGlance <= 0) {
      _nextGlance = _randomBetween(1.8, 4.5);
      if (_random.nextDouble() < 0.4) {
        _glanceX = 0;
        _glanceY = 0;
      } else {
        _glanceX = _randomBetween(-0.55, 0.55);
        _glanceY = _randomBetween(-0.45, 0.1);
      }
    }
    b.face
      ..lookX += _glanceX
      ..lookY += _glanceY;
  }

  void _blink(ZakioPose b, double dt) {
    if (life != ZakioLife.still) {
      _nextBlink -= dt;
      if (_nextBlink <= 0 && _blinkT < 0) {
        _blinkT = 0;
        // Now and then a quick double blink — never a triple.
        _doubleBlink = !_secondBlink && _random.nextDouble() < 0.18;
        _secondBlink = false;
        _nextBlink = _randomBetween(2.2, 5.2);
      }
    }
    if (_blinkT < 0) return;
    _blinkT += dt;
    // Snap shut (70 ms), hold a beat, open slower (90 ms) — a real blink.
    const close = 0.07;
    const hold = 0.03;
    const open = 0.09;
    final s = _blinkT;
    final double v;
    if (s < close) {
      v = ZakioCurves.easeInCubic(s / close);
    } else if (s < close + hold) {
      v = 1;
    } else {
      v = 1 - ZakioCurves.easeOutCubic((s - close - hold) / open);
    }
    b.face
      ..closeLeft = math.max(b.face.closeLeft, v)
      ..closeRight = math.max(b.face.closeRight, v);
    if (s >= close + hold + open) {
      _blinkT = -1;
      if (_doubleBlink) {
        _doubleBlink = false;
        _secondBlink = true;
        _nextBlink = 0.12;
      }
    }
  }

  void _springs(ZakioPose b, double dt) {
    pose.setFrom(b);
    // Where the head is, roughly — its velocity drives the follow-through.
    final headX = b.offsetX + math.sin(b.lean) * 160 + b.headTilt * 60;
    final headY = b.offsetY + b.headLift + b.squash * 170;
    final vx = dt > 0 ? (headX - _headX) / dt : 0.0;
    final vy = dt > 0 ? (headY - _headY) / dt : 0.0;
    final turnSpeed = dt > 0 ? (b.turn - _previousTurn) / dt : 0.0;
    _headX = headX;
    _headY = headY;
    _previousTurn = b.turn;

    // Arms lag the body's travel: rising, they trail down; falling, they float.
    final travelY = b.offsetY;
    final inertia = dt > 0 ? ((travelY - _travelY) / dt * 0.003).clamp(-0.4, 0.6) : 0.0;
    _travelY = travelY;
    _raiseLeft.step(b.armLeft.raise + inertia, dt);
    _raiseRight.step(b.armRight.raise + inertia, dt);
    _swingLeft.step(b.armLeft.swing, dt);
    _swingRight.step(b.armRight.swing, dt);
    pose.armLeft
      ..raise = _raiseLeft.value
      ..swing = _swingLeft.value
      ..bend = b.armLeft.bend + (-_raiseLeft.velocity * 0.03).clamp(-0.6, 0.6);
    pose.armRight
      ..raise = _raiseRight.value
      ..swing = _swingRight.value
      ..bend = b.armRight.bend + (-_raiseRight.velocity * 0.03).clamp(-0.6, 0.6);

    _lean.step(b.lean, dt);
    _turn.step(b.turn, dt);
    _jiggle.step(0, dt);
    pose
      ..lean = _lean.value
      ..turn = _turn.value
      ..squash = b.squash + _jiggle.value;

    _lookX.step(b.face.lookX, dt);
    _lookY.step(b.face.lookY, dt);
    pose.face
      ..lookX = _lookX.value
      ..lookY = _lookY.value;

    _stepAntenna(_antennaLeft, -1, b, vx, vy, turnSpeed, dt);
    _stepAntenna(_antennaRight, 1, b, vx, vy, turnSpeed, dt);
    pose
      ..antennaLeft = _antennaLeft.value
      ..antennaRight = _antennaRight.value;
  }

  /// An antenna trails the head: rising, it droops outward; falling, it
  /// perks up; moving sideways or turning, it lags behind. [side] −1 = left.
  void _stepAntenna(ZakioSpring spring, double side, ZakioPose b, double vx, double vy, double turnSpeed, double dt) {
    final sway = life == ZakioLife.full ? 0.05 * math.sin(b.clock * 1.7 + side) : 0.0;
    final droop = (-vy * 0.003).clamp(-0.35, 0.35);
    final lag = (-vx * 0.003 - turnSpeed * 0.12).clamp(-0.4, 0.4);
    final target = side * droop + lag - side * b.antennaPerk * 0.35 + sway;
    spring.step(target, dt);
  }
}
