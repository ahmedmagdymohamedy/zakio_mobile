import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_rig.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';

/// Applies [move] at [t] seconds (progress from its length) onto a resting pose.
ZakioPose _poseAt(ZakioMove move, double t, {double weight = 1}) {
  final frame = ZakioMoveFrame()
    ..body = (ZakioPose()..resetBody())
    ..previousT = t
    ..t = t
    ..p = move.loops ? 0 : (t / move.seconds!).clamp(0.0, 1.0)
    ..weight = weight;
  move.apply(frame);
  return frame.body;
}

/// The body channels of [pose] — the face blends separately.
List<double> _channels(ZakioPose p) => [
  p.offsetX,
  p.offsetY,
  p.squash,
  p.lean,
  p.turn,
  p.headTurn,
  p.headTilt,
  p.headLift,
  p.antennaPerk,
  for (final arm in [p.armLeft, p.armRight]) ...[arm.raise, arm.swing, arm.bend, arm.reach],
  for (final leg in [p.legLeft, p.legRight]) ...[leg.swing, leg.lift],
];

void _expectSame(ZakioPose a, ZakioPose b) {
  final x = _channels(a);
  final y = _channels(b);
  for (var i = 0; i < x.length; i++) {
    expect(x[i], closeTo(y[i], 1e-6), reason: 'channel $i');
  }
}

/// Each loop's cycle in seconds — a new loop adds its line here.
final Map<ZakioMove, double> _loopCycles = {
  ZakioMoves.walkRight: ZakioWalk.cycle,
  ZakioMoves.walkLeft: ZakioWalk.cycle,
};

void main() {
  final rest = ZakioPose()..resetBody();

  group('moves', () {
    test('every one-shot starts and ends exactly at rest', () {
      for (final move in ZakioMoves.all.where((m) => !m.loops)) {
        _expectSame(_poseAt(move, 0), rest);
        _expectSame(_poseAt(move, move.seconds!), rest);
      }
    });

    test('every loop is at rest with no weight, and repeats every cycle', () {
      for (final move in ZakioMoves.all.where((m) => m.loops)) {
        _expectSame(_poseAt(move, 0.37, weight: 0), rest);
        _expectSame(_poseAt(move, 0.37), _poseAt(move, 0.37 + _loopCycles[move]!));
      }
    });

    test('the walk turns Zakio 60° away from the camera, toward where he walks', () {
      expect(_poseAt(ZakioMoves.walkRight, 0.5).turn, closeTo(ZakioWalk.turnAngle, 1e-9));
      expect(_poseAt(ZakioMoves.walkLeft, 0.5).turn, closeTo(-ZakioWalk.turnAngle, 1e-9));
      expect(ZakioWalk.turnAngle, closeTo(60 * math.pi / 180, 1e-12));
    });

    test('the wave raises an arm high', () {
      expect(_poseAt(ZakioMoves.wave, 1).armRight.raise, greaterThan(1.2));
    });

    test('celebrating, Zakio jumps with both arms up', () {
      final peak = _poseAt(ZakioMoves.celebrate, 0.75);
      expect(peak.offsetY, lessThan(-30));
      expect(peak.armLeft.raise, greaterThan(1.2));
      expect(peak.armRight.raise, greaterThan(1.2));
    });

    test('sad, Zakio sits with his legs pulled up and a tear rolls', () {
      final controller = ZakioController(seed: 1)..life = ZakioLife.still;
      controller.play(ZakioMoves.sad);
      for (var i = 0; i < 132; i++) {
        controller.advance(1 / 60);
      }
      expect(controller.pose.offsetY, greaterThan(12));
      expect(controller.pose.legLeft.swing, greaterThan(0.8));
      expect(controller.pose.face.tear, greaterThan(0));
      expect(controller.pose.antennaPerk, lessThan(-0.5));
      controller.dispose();
    });
  });

  group('controller', () {
    test('a one-shot plays, ends, and the figure can sleep again', () {
      final controller = ZakioController(seed: 1)..life = ZakioLife.lite;
      controller.play(ZakioMoves.wave);
      expect(controller.canSleep, isFalse);
      for (var i = 0; i < 600; i++) {
        controller.advance(1 / 60);
      }
      expect(controller.canSleep, isTrue);
      controller.dispose();
    });

    test('a loop runs until stopped, then turns back to face the camera', () {
      final controller = ZakioController(seed: 1)..life = ZakioLife.still;
      controller.loop(ZakioMoves.walkRight);
      for (var i = 0; i < 120; i++) {
        controller.advance(1 / 60);
      }
      expect(controller.isLooping, isTrue);
      expect(controller.pose.turn, greaterThan(0.9));
      controller.stop();
      for (var i = 0; i < 240; i++) {
        controller.advance(1 / 60);
      }
      expect(controller.isLooping, isFalse);
      expect(controller.pose.turn.abs(), lessThan(0.01));
      controller.dispose();
    });
  });

  group('turning', () {
    test('facing the camera, a mark on the head stays where it was drawn', () {
      final view = ZakioView()..setTurn(0);
      final eye = ZakioRig.eyeCenter(-1);
      expect(ZakioRig.instance.headLathe.project(eye, view), eye);
    });

    test('turned toward the right, the face slides right and the far eye hides', () {
      final view = ZakioView()..setTurn(ZakioWalk.turnAngle);
      final head = ZakioRig.instance.headLathe;
      const middle = Offset(ZakioRig.cx, ZakioRig.eyeY);
      expect(head.project(middle, view).dx, greaterThan(ZakioRig.cx + 40));
      expect(head.squeeze(ZakioRig.eyeCenter(1), view), lessThan(0.2));
      expect(head.squeeze(ZakioRig.eyeCenter(-1), view), greaterThan(0.6));
    });
  });

  testWidgets('ZakioMascot draws, waves and walks without errors', (tester) async {
    final controller = ZakioController(seed: 1);
    await tester.pumpWidget(Center(child: ZakioMascot(controller: controller, size: 160)));
    controller.play(ZakioMoves.wave);
    await tester.pump(const Duration(milliseconds: 600));
    controller.loop(ZakioMoves.walkLeft);
    await tester.pump(const Duration(milliseconds: 600));
    controller.stop();
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
