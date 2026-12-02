import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_renderer.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';

/// Review renders of the mascot for the owner (`.ai/rules/zakio_mascot.md`),
/// written as PNGs to `REVIEW_OUT` — never committed. Skipped unless
/// `REVIEW_OUT` is set, so a plain `flutter test` costs nothing.
///
///   REVIEW_OUT=dir MODE=film MOVE=wave EVERY=0.1 CELL=160 \
///   flutter test test/dev/zakio_mascot_review_test.dart
///
/// still — the resting mascot, big (CELL px wide, default 480).
/// turns — the resting mascot turned 0°…90° in 15° steps.
/// film  — MOVE (wave | celebrate | sad | walkRight | walkLeft) as a filmstrip, one frame every
///         EVERY seconds; a loop is filmed for SECONDS (default 2.2), then
///         stopped and filmed while it blends out.
/// frame — one big frame of MOVE at AT seconds (CELL px wide, default 480).
/// eyes  — the lids: half shut, nearly shut, shut, a wink, a happy squint.
/// ALSO=move@s (film / frame) also plays a one-shot s seconds in — on top of a walk.
/// THEME=dark renders on the dark theme's background (default: light).
final String? _out = Platform.environment['REVIEW_OUT'];
final AppThemeColors _stage = Platform.environment['THEME'] == 'dark' ? AppThemeColors.dark : AppThemeColors.light;
final String _mode = Platform.environment['MODE'] ?? 'still';
final String _move = Platform.environment['MOVE'] ?? 'wave';
final double _every = double.tryParse(Platform.environment['EVERY'] ?? '') ?? 0.1;
final double _seconds = double.tryParse(Platform.environment['SECONDS'] ?? '') ?? 2.2;
final double? _cell = double.tryParse(Platform.environment['CELL'] ?? '');
final double _at = double.tryParse(Platform.environment['AT'] ?? '') ?? 1;
final List<String>? _also = Platform.environment['ALSO']?.split('@');

/// Advances [controller] by [dt] from [t], starting the extra one-shot when due.
void _step(ZakioController controller, double t, double dt) {
  final also = _also;
  if (also != null) {
    final at = double.parse(also[1]);
    if (t <= at && t + dt > at) controller.play(_named(also[0]));
  }
  controller.advance(dt);
}

Future<void> _save(String name, Size size, void Function(Canvas canvas) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(Offset.zero & size, Paint()..color = _stage.background);
  draw(canvas);
  final image = await recorder.endRecording().toImage(size.width.ceil(), size.height.ceil());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File('$_out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

/// Room left above each cell for jumps and confetti (a fraction of its height).
const double _headroom = 0.22;

/// Lays [count] cells of [cell] × cell·aspect out in rows of [perRow], each
/// with headroom above the figure.
Future<void> _grid(String name, int count, int perRow, double cell, void Function(Canvas canvas, int index, Size size) paint) {
  final cellSize = Size(cell, cell * ZakioMetrics.aspect);
  final rowHeight = cellSize.height * (1 + _headroom);
  final rows = (count / perRow).ceil();
  return _save(name, Size(cell * math.min(count, perRow), rowHeight * rows), (canvas) {
    for (var i = 0; i < count; i++) {
      canvas.save();
      canvas.translate(cell * (i % perRow), rowHeight * (i ~/ perRow) + cellSize.height * _headroom);
      paint(canvas, i, cellSize);
      canvas.restore();
    }
  });
}

ZakioMove _named(String name) => switch (name) {
  'wave' => ZakioMoves.wave,
  'celebrate' => ZakioMoves.celebrate,
  'sad' => ZakioMoves.sad,
  'walkRight' => ZakioMoves.walkRight,
  'walkLeft' => ZakioMoves.walkLeft,
  _ => throw ArgumentError('Unknown MOVE "$name"'),
};

void main() {
  test('mascot review renders', () async {
    final out = _out;
    if (out == null) return;
    Directory(out).createSync(recursive: true);
    final renderer = ZakioRenderer();

    if (_mode == 'still') {
      final cell = _cell ?? 480;
      final pose = ZakioPose();
      await _grid('still', 1, 1, cell, (canvas, _, size) => renderer.paint(canvas, size, pose, floorShadow: _stage.mascotShadow, glow: _stage.mascotGlow));
      return;
    }

    if (_mode == 'turns') {
      final cell = _cell ?? 220;
      await _grid('turns', 7, 7, cell, (canvas, i, size) {
        final pose = ZakioPose()..turn = i * 15 * math.pi / 180;
        renderer.paint(canvas, size, pose, floorShadow: _stage.mascotShadow, glow: _stage.mascotGlow);
      });
      return;
    }

    if (_mode == 'eyes') {
      final cell = _cell ?? 220;
      final faces = <void Function(ZakioFace face)>[
        (f) => f.closeLeft = f.closeRight = 0.5,
        (f) => f.closeLeft = f.closeRight = 0.9,
        (f) => f.closeLeft = f.closeRight = 1,
        (f) => f
          ..closeRight = 1
          ..closedStyle = ZakioClosedEye.happy
          ..smile = 1,
        (f) => f
          ..happyEyes = 1
          ..smile = 1
          ..mouthOpen = 0.4,
      ];
      await _grid('eyes', faces.length, faces.length, cell, (canvas, i, size) {
        final pose = ZakioPose();
        faces[i](pose.face);
        renderer.paint(canvas, size, pose, floorShadow: _stage.mascotShadow, glow: _stage.mascotGlow);
      });
      return;
    }

    final move = _named(_move);
    final controller = ZakioController(seed: 1)..life = ZakioLife.still;
    const dt = 1 / 120;
    if (_mode == 'frame') {
      move.loops ? controller.loop(move) : controller.play(move);
      for (var t = 0.0; t < _at; t += dt) {
        _step(controller, t, dt);
      }
      await _grid('frame_${_move}_$_at', 1, 1, _cell ?? 480, (canvas, _, size) => renderer.paint(canvas, size, controller.pose, effects: controller, floorShadow: _stage.mascotShadow, glow: _stage.mascotGlow));
      return;
    }
    final frames = <ZakioPose>[];
    final effects = <void Function(Canvas canvas, Size size)>[];
    var t = 0.0;
    var next = 0.0;
    final total = move.loops ? _seconds + move.blendSeconds + 0.6 : move.seconds! + 0.4;
    move.loops ? controller.loop(move) : controller.play(move);
    while (t <= total) {
      if (move.loops && t >= _seconds && controller.isLooping) controller.stop();
      if (t >= next - 1e-9) {
        final pose = ZakioPose()..setFrom(controller.pose);
        frames.add(pose);
        final recorder = ui.PictureRecorder();
        final cellSize = Size(_cell ?? 160, (_cell ?? 160) * ZakioMetrics.aspect);
        renderer.paint(Canvas(recorder), cellSize, pose, effects: controller, floorShadow: _stage.mascotShadow, glow: _stage.mascotGlow);
        final picture = recorder.endRecording();
        effects.add((canvas, _) => canvas.drawPicture(picture));
        next += _every;
      }
      _step(controller, t, dt);
      t += dt;
    }
    await _grid('film_$_move', frames.length, 8, _cell ?? 160, (canvas, i, size) => effects[i](canvas, size));
  });
}
