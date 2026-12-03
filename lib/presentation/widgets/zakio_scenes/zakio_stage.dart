import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';

/// Zakio in his scenes — the one widget that puts environments on screen
/// (`.ai/rules/zakio_mascot.md`, "Environments").
///
/// One Zakio for all the [scenes]: [page] says which scene shows (1.5 =
/// halfway from the second to the third, as a `PageView` reports it). While
/// the page moves, the scenes cross-fade and slide a little, and Zakio walks
/// from one scene's spot to the next; once it settles, that scene's clock
/// runs and its cues play. Without [page] the first scene simply plays.
///
/// Right-to-left screens draw the scenes mirrored (Zakio himself is never
/// mirrored — his cues pick their mirrored twin). With reduced motion every
/// scene stands still on its poster frame and Zakio drops to `lite`.
///
/// Performance: one ticker for the scene clocks plus Zakio's own; the
/// painters repaint without a rebuild; the stage sits in a `RepaintBoundary`.
class ZakioStage extends StatefulWidget {
  const ZakioStage({super.key, required this.scenes, this.page, this.alignment = Alignment.center});

  final List<ZakioScene> scenes;
  final ValueListenable<double>? page;

  /// Where the scene's box sits when the stage is taller or wider than it —
  /// `bottomCenter` keeps it right on top of what follows, with the room
  /// above for jumps and confetti.
  final Alignment alignment;

  @override
  State<ZakioStage> createState() => _ZakioStageState();
}

class _ZakioStageState extends State<ZakioStage> with SingleTickerProviderStateMixin {
  final ZakioController _zakio = ZakioController();
  final _StageClock _clock = _StageClock();
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  bool _reducedMotion = false;
  bool _isMirrored = false;

  /// Two clocks per scene, both back to 0 once it has left the screen:
  /// [_shown] runs whenever it is visible (entrances, drifts — so a scene
  /// swiped in is already alive); [_times] runs only while it is the
  /// settled page (its cycle and cues — so no cue is missed mid-swipe).
  late List<double> _shown;
  late List<double> _times;

  /// Zakio's feet last frame (design units) and how long he keeps walking
  /// after the page stops moving under him.
  double _lastFeetX = double.nan;
  double _walkHold = 0;

  static const double _walkHoldSeconds = 0.18;

  @override
  void initState() {
    super.initState();
    _shown = List.filled(widget.scenes.length, 0);
    _times = List.filled(widget.scenes.length, 0);
    _ticker = createTicker(_onTick);
    widget.page?.addListener(_clock.tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isMirrored = Directionality.of(context) == TextDirection.rtl;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduced == _reducedMotion && (_ticker.isActive || reduced)) return;
    _reducedMotion = reduced;
    if (reduced) {
      _ticker.stop();
      _zakio.stop();
    } else if (!_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
    _clock.tick();
  }

  @override
  void didUpdateWidget(ZakioStage old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) {
      old.page?.removeListener(_clock.tick);
      widget.page?.addListener(_clock.tick);
    }
    if (old.scenes.length != widget.scenes.length) {
      _shown = List.filled(widget.scenes.length, 0);
      _times = List.filled(widget.scenes.length, 0);
    }
  }

  @override
  void dispose() {
    widget.page?.removeListener(_clock.tick);
    _ticker.dispose();
    _zakio.dispose();
    _clock.dispose();
    super.dispose();
  }

  double get _page => (widget.page?.value ?? 0).clamp(0.0, widget.scenes.length - 1.0);

  void _onTick(Duration elapsed) {
    final dt = math.min((elapsed - _lastElapsed).inMicroseconds / 1e6, 0.05);
    _lastElapsed = elapsed;
    final page = _page;
    final current = page.round();
    final isSettled = (page - current).abs() < 0.001;
    for (var i = 0; i < _times.length; i++) {
      final isVisible = (page - i).abs() < 1;
      _shown[i] = isVisible ? _shown[i] + dt : 0;
      if (!isVisible) _times[i] = 0;
    }
    if (isSettled) _advance(current, dt);
    _walk(isSettled, dt);
    _clock.tick();
  }

  /// Runs the settled scene's clock and plays every cue it passes.
  void _advance(int index, double dt) {
    final scene = widget.scenes[index];
    final before = _times[index];
    final after = before + dt;
    _times[index] = after;
    for (final cue in scene.cues) {
      if (_passes(cue.at, before, after, scene.cycle)) {
        final move = cue.moveFor(isMirrored: _isMirrored);
        move.loops ? _zakio.loop(move) : _zakio.play(move);
      }
    }
  }

  /// True when the cycle time [at] falls in (before, after].
  static bool _passes(double at, double before, double after, double cycle) {
    final lap = (before / cycle).floorToDouble() * cycle;
    for (final start in [lap, lap + cycle]) {
      final t = start + at;
      if (t > before && t <= after) return true;
    }
    return false;
  }

  /// While the page moves Zakio across, he walks toward where he is going.
  void _walk(bool isSettled, double dt) {
    final feetX = _feet(_page).dx * (_isMirrored ? -1 : 1);
    final dx = _lastFeetX.isNaN ? 0.0 : feetX - _lastFeetX;
    _lastFeetX = feetX;
    if (!isSettled && dx.abs() > 0.05) {
      _walkHold = _walkHoldSeconds;
      _zakio.loop(dx > 0 ? ZakioMoves.walkRight : ZakioMoves.walkLeft);
    } else if (_walkHold > 0) {
      _walkHold -= dt;
      if (_walkHold <= 0 && _zakio.isLooping) _zakio.stop();
    }
  }

  /// Zakio's feet at [page] (design units, unmirrored): between two scenes,
  /// part of the way from one's spot to the other's.
  Offset _feet(double page) {
    final from = page.floor().clamp(0, widget.scenes.length - 1);
    final to = math.min(from + 1, widget.scenes.length - 1);
    final k = page - from;
    final a = _sceneFeet(from);
    if (to == from || k <= 0) return a;
    return Offset.lerp(a, _sceneFeet(to), Curves.easeInOut.transform(k.clamp(0.0, 1.0)))!;
  }

  Offset _sceneFeet(int index) {
    final scene = widget.scenes[index];
    return scene.mascotFeet(_cycleTime(scene, index));
  }

  double _cycleTime(ZakioScene scene, int index) => _reducedMotion ? scene.posterTime : _times[index] % scene.cycle;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, box) {
          final layout = _StageLayout(Size(box.maxWidth, box.maxHeight), _isMirrored, widget.alignment);
          final painterArgs = _ScenePainterArgs(this, layout, context.appColors, Theme.of(context).brightness == Brightness.dark);
          final mascotSize = ZakioSceneMetrics.mascotWidth * layout.scale;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _ScenePainter(painterArgs, front: false))),
              Positioned(
                left: 0,
                top: 0,
                child: AnimatedBuilder(
                  animation: _clock,
                  builder: (context, child) => Transform.translate(offset: layout.mascotTopLeft(_feet(_page), mascotSize), child: child),
                  child: ZakioMascot(controller: _zakio, size: mascotSize),
                ),
              ),
              Positioned.fill(child: CustomPaint(painter: _ScenePainter(painterArgs, front: true))),
            ],
          );
        },
      ),
    );
  }
}

/// Ticks the painters and Zakio's position without rebuilding the stage.
class _StageClock extends ChangeNotifier {
  void tick() => notifyListeners();
}

/// Where the design box sits in the stage, and how big.
class _StageLayout {
  factory _StageLayout(Size size, bool isMirrored, Alignment alignment) {
    final scale = math.min(size.width / ZakioSceneMetrics.width, size.height / ZakioSceneMetrics.height);
    final box = const Size(ZakioSceneMetrics.width, ZakioSceneMetrics.height) * scale;
    return _StageLayout._(size, isMirrored, scale, alignment.alongOffset(size - box as Offset));
  }

  const _StageLayout._(this.size, this.isMirrored, this.scale, this.origin);

  final Size size;
  final bool isMirrored;
  final double scale;
  final Offset origin;

  /// A design point → the stage, mirrored for right-to-left.
  Offset toStage(Offset design) {
    final x = isMirrored ? ZakioSceneMetrics.width - design.dx : design.dx;
    return origin + Offset(x, design.dy) * scale;
  }

  /// Top-left of a Zakio [size] wide whose feet stand on [feet].
  Offset mascotTopLeft(Offset feet, double size) {
    final at = toStage(feet);
    return at - Offset(size / 2, size * ZakioMetrics.aspect * ZakioMetrics.ground / ZakioMetrics.height);
  }
}

class _ScenePainterArgs {
  _ScenePainterArgs(this.stage, this.layout, this.colors, this.isDark);

  final _ZakioStageState stage;
  final _StageLayout layout;
  final AppThemeColors colors;
  final bool isDark;
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.args, {required this.front}) : super(repaint: args.stage._clock);

  final _ScenePainterArgs args;
  final bool front;

  static final ZakioSceneFrame _frame = ZakioSceneFrame();

  @override
  void paint(Canvas canvas, Size size) {
    final stage = args.stage;
    final layout = args.layout;
    final page = stage._page;
    final scenes = stage.widget.scenes;
    for (var i = 0; i < scenes.length; i++) {
      final opacity = 1 - (page - i).abs();
      if (opacity <= 0) continue;
      final scene = scenes[i];
      canvas.save();
      canvas.translate(layout.origin.dx, layout.origin.dy);
      canvas.scale(layout.scale);
      if (layout.isMirrored) {
        canvas.translate(ZakioSceneMetrics.width, 0);
        canvas.scale(-1, 1);
      }
      canvas.translate((i - page) * ZakioSceneMetrics.parallax, 0);
      _frame
        ..canvas = canvas
        ..t = stage._reducedMotion ? scene.posterTime : stage._shown[i]
        ..cycleT = stage._cycleTime(scene, i)
        ..opacity = Curves.easeInOut.transform(opacity.clamp(0.0, 1.0))
        ..colors = args.colors
        ..isDark = args.isDark;
      front ? scene.paintFront(_frame) : scene.paintBehind(_frame);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.args.layout.size != args.layout.size || old.args.colors != args.colors || old.args.isDark != args.isDark || old.args.layout.isMirrored != args.layout.isMirrored || old.args.stage != args.stage;
}
