import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/presentation/widgets/app_button.dart';
import 'package:zakio/presentation/widgets/app_button_colors.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';

/// The mascot lab: play every animation, walk Zakio across the screen,
/// slow time down, and see him small. A developer tool, never shipped to
/// families, so its labels are not translated.
class MascotLabScreen extends StatefulWidget {
  const MascotLabScreen({super.key});

  @override
  State<MascotLabScreen> createState() => _MascotLabScreenState();
}

class _MascotLabScreenState extends State<MascotLabScreen> {
  final ZakioController _zakio = ZakioController();

  /// +1 walking right, −1 left, 0 standing.
  double _facing = 0;
  bool _crossing = false;
  bool _slow = false;

  void _walk(double facing) {
    _zakio.loop(facing > 0 ? ZakioMoves.walkRight : ZakioMoves.walkLeft);
    setState(() => _facing = facing);
  }

  void _stop() {
    _zakio.stop();
    setState(() => _facing = 0);
  }

  void _toggleSlow() {
    setState(() => _slow = !_slow);
    _zakio.timeScale = _slow ? 0.25 : 1;
  }

  @override
  void dispose() {
    _zakio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => _LabStage(
                  controller: _zakio,
                  // Room above him for jumps and confetti.
                  size: math.min(box.maxWidth * 0.55, box.maxHeight * 0.62 / ZakioMetrics.aspect),
                  width: box.maxWidth,
                  facing: _facing,
                  crossing: _crossing,
                  timeScale: _slow ? 0.25 : 1,
                ),
              ),
            ),
            const _SmallMascots(),
            Padding(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              child: Wrap(
                spacing: 10,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  _LabButton('Say hi', () => _zakio.play(ZakioMoves.wave)),
                  _LabButton('Celebrate', () => _zakio.play(ZakioMoves.celebrate)),
                  _LabButton('Sad', () => _zakio.play(ZakioMoves.sad)),
                  _LabButton('Walk left', () => _walk(-1)),
                  _LabButton('Walk right', () => _walk(1)),
                  _LabButton('Stop', _facing == 0 ? null : _stop),
                  _LabButton('Cross the screen', () => setState(() => _crossing = !_crossing), isOn: _crossing),
                  _LabButton('Slow motion', _toggleSlow, isOn: _slow),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The big mascot. While walking with "cross the screen" on, it travels at
/// the walk's own speed (so the planted foot stays put) and wraps round.
class _LabStage extends StatefulWidget {
  const _LabStage({required this.controller, required this.size, required this.width, required this.facing, required this.crossing, required this.timeScale});

  final ZakioController controller;
  final double size;
  final double width;
  final double facing;
  final bool crossing;
  final double timeScale;

  @override
  State<_LabStage> createState() => _LabStageState();
}

class _LabStageState extends State<_LabStage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _x = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (widget.facing == 0 || !widget.crossing) return;
    final speed = ZakioWalk.travelSpeed * widget.size / ZakioMetrics.width * widget.timeScale;
    final edge = (widget.width + widget.size) / 2;
    setState(() {
      _x += widget.facing * speed * dt;
      if (_x.abs() > edge) _x = -_x.sign * edge;
    });
  }

  @override
  void didUpdateWidget(_LabStage old) {
    super.didUpdateWidget(old);
    // Back to the middle only when crossing is switched off — Stop leaves him where he is.
    if (old.crossing && !widget.crossing) _x = 0;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Transform.translate(
          offset: Offset(_x, 0),
          child: ZakioMascot(controller: widget.controller, size: widget.size),
        ),
      ),
    );
  }
}

/// Zakio at avatar and card sizes, idling in `lite` — the small sizes must
/// still read.
class _SmallMascots extends StatelessWidget {
  const _SmallMascots();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ZakioMascot(size: 40, life: ZakioLife.lite),
        SizedBox(width: 24),
        ZakioMascot(size: 64, life: ZakioLife.lite),
        SizedBox(width: 24),
        ZakioMascot(size: 96, life: ZakioLife.lite),
      ],
    );
  }
}

class _LabButton extends StatelessWidget {
  const _LabButton(this.text, this.onTap, {this.isOn = true});

  final String text;
  final VoidCallback? onTap;
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      text: text,
      onTap: onTap,
      width: 150,
      height: 48,
      colors: isOn ? AppButtonColors.primary : AppButtonColors.secondary,
    );
  }
}
