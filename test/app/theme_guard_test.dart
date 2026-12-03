import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The look is decided in one place (`.ai/rules/design_guidelines.md`): only
/// these files may name a colour. Every widget and screen reads the theme —
/// `Theme.of(context)` or `context.appColors`.
const Set<String> _colourFiles = {
  'lib/app/app_theme.dart',
  'lib/core/resources/app_colors.dart',
  'lib/core/extensions/color_ext.dart',
  'lib/presentation/widgets/zakio_mascot/drawing/zakio_palette.dart',
  'lib/presentation/widgets/zakio_scenes/zakio_scene_palette.dart',
};

final RegExp _colour = RegExp(r'\bAppColors\.|(?<![A-Za-z])Colors\.|\bColor\(0x');

void main() {
  test('no colour is picked outside the theme and the palettes', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart') || _colourFiles.contains(entity.path)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_colour.hasMatch(lines[i])) offenders.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: 'Take colours from the theme (context.appColors / Theme.of(context)) instead.');
  });
}
