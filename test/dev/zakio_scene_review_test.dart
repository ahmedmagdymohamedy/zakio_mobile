import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scenes.dart';

/// Review renders of Zakio's scenes for the owner (`.ai/rules/zakio_mascot.md`),
/// written as PNGs to `REVIEW_OUT` — never committed. Skipped unless
/// `REVIEW_OUT` is set, so a plain `flutter test` costs nothing.
///
///   REVIEW_OUT=dir SCENE=puzzle AT=0.5,1.7,3,5.6 THEME=dark DIR=rtl \
///   flutter test test/dev/zakio_scene_review_test.dart
///
/// SCENE — a name in `ZakioScenes.byName`, or `all` (default).
/// AT    — the seconds to capture, comma-separated (default 0.4,1.6,3,4.5,6),
///         laid side by side in one sheet per scene.
/// WIDTH — the stage's width in px (default 360; it is 300/360 as tall).
/// THEME=dark renders on the dark theme (default: light); DIR=rtl mirrors.
final String? _out = Platform.environment['REVIEW_OUT'];
final bool _dark = Platform.environment['THEME'] == 'dark';
final bool _rtl = Platform.environment['DIR'] == 'rtl';
final String _scene = Platform.environment['SCENE'] ?? 'all';
final List<double> _times = (Platform.environment['AT'] ?? '0.4,1.6,3,4.5,6').split(',').map(double.parse).toList();
final double _width = double.tryParse(Platform.environment['WIDTH'] ?? '') ?? 360;

void main() {
  testWidgets('scene review renders', (tester) async {
    final out = _out;
    if (out == null) return;
    Directory(out).createSync(recursive: true);
    final names = _scene == 'all' ? ZakioScenes.byName.keys.toList() : [_scene];
    final size = Size(_width, _width * ZakioSceneMetrics.height / ZakioSceneMetrics.width);
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    for (final name in names) {
      final scene = ZakioScenes.byName[name] ?? (throw ArgumentError('Unknown SCENE "$name"'));
      final key = GlobalKey();
      await tester.pumpWidget(_Stage(boundaryKey: key, scene: scene, dark: _dark, rtl: _rtl, size: size));
      var t = 0.0;
      final frames = <ui.Image>[];
      for (final at in _times) {
        while (t < at - 1e-6) {
          await tester.pump(const Duration(milliseconds: 1000 ~/ 60));
          t += 1 / 60;
        }
        await tester.runAsync(() async {
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          frames.add(await boundary.toImage(pixelRatio: 2));
        });
      }
      await tester.runAsync(() => _saveSheet('$out/scene_$name${_dark ? '_dark' : ''}${_rtl ? '_rtl' : ''}.png', frames));
      await tester.pumpWidget(const SizedBox());
    }
  });
}

/// Lays [frames] side by side into one PNG.
Future<void> _saveSheet(String path, List<ui.Image> frames) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  var x = 0.0;
  for (final frame in frames) {
    canvas.drawImage(frame, Offset(x, 0), Paint());
    x += frame.width;
  }
  final sheet = await recorder.endRecording().toImage(x.toInt(), frames.first.height);
  final bytes = await sheet.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

class _Stage extends StatelessWidget {
  const _Stage({required this.boundaryKey, required this.scene, required this.dark, required this.rtl, required this.size});

  final GlobalKey boundaryKey;
  final ZakioScene scene;
  final bool dark;
  final bool rtl;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final colors = dark ? AppThemeColors.dark : AppThemeColors.light;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Theme(
        data: ThemeData(brightness: dark ? Brightness.dark : Brightness.light, extensions: [colors]),
        child: RepaintBoundary(
          key: boundaryKey,
          child: ColoredBox(
            color: colors.background,
            child: Center(
              child: SizedBox.fromSize(
                size: size,
                child: ZakioStage(scenes: [scene]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
