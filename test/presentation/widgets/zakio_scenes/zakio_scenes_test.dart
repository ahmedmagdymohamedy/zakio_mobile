import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/pages/splash/widgets/splash_logo.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scenes.dart';
import 'package:zakio/presentation/widgets/zakio_wordmark/zakio_wordmark.dart';

void main() {
  group('every scene', () {
    for (final entry in ZakioScenes.byName.entries) {
      final scene = entry.value;
      test('${entry.key}: cues fall inside the cycle and are one-shots', () {
        expect(scene.posterTime, inInclusiveRange(0, scene.cycle));
        for (final cue in scene.cues) {
          expect(cue.at, inInclusiveRange(0, scene.cycle), reason: 'cue at ${cue.at}');
          expect(cue.moveFor(isMirrored: false).loops, isFalse);
          expect(cue.moveFor(isMirrored: true).loops, isFalse);
          // A one-shot that runs past the cycle would be cut by its own next lap.
          expect(cue.at + cue.moveFor(isMirrored: false).seconds!, lessThanOrEqualTo(scene.cycle + 1e-9), reason: 'cue at ${cue.at}');
        }
      });

      test('${entry.key}: Zakio always stands inside the scene', () {
        for (var t = 0.0; t < scene.cycle; t += 0.05) {
          final feet = scene.mascotFeet(t);
          expect(feet.dx, inInclusiveRange(ZakioSceneMetrics.mascotWidth / 2, ZakioSceneMetrics.width - ZakioSceneMetrics.mascotWidth / 2), reason: 't $t');
          expect(feet.dy, inInclusiveRange(0, ZakioSceneMetrics.height), reason: 't $t');
        }
      });
    }
  });

  test('the steps scene climbs once and ends with Zakio on the top step', () {
    final steps = ZakioScenes.steps;
    expect(steps.repeats, isFalse);
    final first = steps.mascotFeet(0.4);
    final top = steps.mascotFeet(4);
    expect(top.dy, lessThan(first.dy));
    expect(top.dx, greaterThan(first.dx));
    expect(steps.mascotFeet(steps.cycle), top);
  });

  test('the welcome scene only waves hello', () {
    expect(ZakioScenes.welcome.cues.map((cue) => cue.move), [ZakioMoves.wave]);
  });

  testWidgets('a scene that plays once holds its last moment: Zakio stays on the top step', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppThemeColors.light]),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 360, height: 300, child: ZakioStage(scenes: [ZakioScenes.steps])),
        ),
      ),
    );
    Future<Offset> zakioAfter(double seconds) async {
      for (var t = 0.0; t < seconds; t += 0.05) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      return tester.getTopLeft(find.byType(ZakioMascot));
    }

    final start = await zakioAfter(0.3);
    final top = await zakioAfter(ZakioScenes.steps.cycle);
    expect(top.dy, lessThan(start.dy));
    // Every frame long after the climb — past where a repeating cycle would
    // send him back down.
    for (var i = 0; i < 2 * ZakioScenes.steps.cycle / 0.25; i++) {
      expect(await zakioAfter(0.25), top);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test("the puzzle snaps shut on Zakio's aha", () {
    final think = ZakioScenes.puzzle.cues.single;
    expect(think.move, ZakioMoves.think);
  });

  testWidgets('a stage plays every scene, swiped through, without errors', (tester) async {
    final page = ValueNotifier<double>(0);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppThemeColors.light]),
        home: SizedBox(
          width: 360,
          height: 300,
          child: ZakioStage(scenes: ZakioScenes.all, page: page),
        ),
      ),
    );
    for (var p = 0.0; p <= ZakioScenes.all.length - 1; p += 0.25) {
      page.value = p;
      await tester.pump(const Duration(milliseconds: 400));
    }
    // Let the last scene play its cues through.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    page.dispose();
  });

  group('reduced motion', () {
    Widget still(Widget child, {Size size = const Size(360, 300)}) => MaterialApp(
      theme: ThemeData(extensions: const [AppThemeColors.light]),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Center(
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ),
    );

    testWidgets('the stage stands still on its poster frames', (tester) async {
      await tester.pumpWidget(still(ZakioStage(scenes: ZakioScenes.all)));
      // Settles: no scene clock keeps ticking (Zakio only wakes to blink).
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the splash logo shows its last frame at once', (tester) async {
      // The splash's own room: a phone screen.
      await tester.pumpWidget(still(const SplashLogo(), size: const Size(390, 600)));
      await tester.pump();
      expect(tester.widget<ZakioWordmark>(find.byType(ZakioWordmark)).reveal!.value, 1);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    });
  });
}
