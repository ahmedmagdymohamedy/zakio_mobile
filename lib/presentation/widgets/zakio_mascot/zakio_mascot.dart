import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_renderer.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_controller.dart';

export 'engine/zakio_controller.dart';
export 'engine/zakio_move.dart';
export 'moves/zakio_moves.dart';

/// Zakio, the app's mascot, drawn entirely in code and animated live — the
/// one entry point (`.ai/rules/zakio_mascot.md`).
///
/// ```dart
/// final zakio = ZakioController();
/// ZakioMascot(controller: zakio, size: 200);
/// zakio.play(ZakioMoves.wave);       // a one-shot
/// zakio.loop(ZakioMoves.walkRight);  // a loop, until zakio.stop()
/// ```
///
/// [size] is the width; the figure is [ZakioMetrics.aspect] times as tall.
/// It may paint a little outside its box (a raised arm, an effect) — give
/// it room rather than clipping it.
///
/// Performance: one ticker per mascot, the painter repaints without a
/// rebuild, shapes are built once, and the mascot sits in its own
/// `RepaintBoundary`. With [life] `lite` (or when the device asks for
/// reduced motion) the ticker stops between blinks and moves. Offstage
/// mascots stop through `TickerMode`.
class ZakioMascot extends StatefulWidget {
  const ZakioMascot({
    super.key,
    this.controller,
    this.size = 200,
    this.life = ZakioLife.full,
    this.onTap,
  });

  /// Optional — without one the mascot makes its own (idle only).
  final ZakioController? controller;
  final double size;
  final ZakioLife life;
  final VoidCallback? onTap;

  @override
  State<ZakioMascot> createState() => _ZakioMascotState();
}

class _ZakioMascotState extends State<ZakioMascot> with SingleTickerProviderStateMixin {
  late ZakioController _controller;
  bool _ownsController = false;
  final ZakioRenderer _renderer = ZakioRenderer();
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  Timer? _wakeTimer;
  final Stopwatch _slept = Stopwatch();
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _bindController();
    _ticker = createTicker(_onTick);
    _start();
  }

  void _bindController() {
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ZakioController();
    _controller.attachWake(_wake);
    _applyLife();
  }

  void _applyLife() {
    _controller.life = _reducedMotion && widget.life == ZakioLife.full ? ZakioLife.lite : widget.life;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduced != _reducedMotion) {
      _reducedMotion = reduced;
      _applyLife();
      _wake();
    }
  }

  @override
  void didUpdateWidget(ZakioMascot old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _controller.attachWake(null);
      if (_ownsController) _controller.dispose();
      _bindController();
      _wake();
    }
    if (old.life != widget.life) {
      _applyLife();
      _wake();
    }
  }

  void _start() {
    if (_ticker.isActive) return;
    _lastElapsed = Duration.zero;
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    _controller.advance(dt);
    if (_controller.canSleep) _sleep();
  }

  /// Stops the ticker; in `lite` a timer brings it back for the next blink.
  void _sleep() {
    _ticker.stop();
    _wakeTimer?.cancel();
    _slept
      ..reset()
      ..start();
    final next = _controller.nextWake;
    if (next != null) _wakeTimer = Timer(next, _wake);
  }

  void _wake() {
    if (!mounted) return;
    _wakeTimer?.cancel();
    _wakeTimer = null;
    if (_slept.isRunning) {
      _slept.stop();
      _controller.skip(_slept.elapsed);
    }
    _start();
  }

  @override
  void dispose() {
    _wakeTimer?.cancel();
    _ticker.dispose();
    _controller.attachWake(null);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // His floor shadow and back-light come from the theme, so he fits the
    // light and the dark background alike.
    final colors = context.appColors;
    final Widget mascot = RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.size, widget.size * ZakioMetrics.aspect),
        painter: _ZakioPainter(_renderer, _controller, colors.mascotShadow, colors.mascotGlow),
      ),
    );
    final VoidCallback? onTap = widget.onTap;
    if (onTap == null) return mascot;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: mascot);
  }
}

class _ZakioPainter extends CustomPainter {
  _ZakioPainter(this.renderer, this.controller, this.floorShadow, this.glow) : super(repaint: controller);

  final ZakioRenderer renderer;
  final ZakioController controller;
  final Color floorShadow;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) => renderer.paint(canvas, size, controller.pose, effects: controller, floorShadow: floorShadow, glow: glow);

  @override
  bool shouldRepaint(_ZakioPainter old) => old.renderer != renderer || old.controller != controller || old.floorShadow != floorShadow || old.glow != glow;
}
