import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zakio/app/app.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/presentation/pages/splash/view/splash_screen.dart';

/// Review renders of the first-launch flow — splash, the four intro pages,
/// the hand-off — at phone size with the real Cairo font, written as PNG
/// sheets to `REVIEW_OUT` (never committed): the flow, and a swipe held at
/// ¼, ½ and ¾ of the way to page 2. Skipped unless `REVIEW_OUT` is set.
///
///   REVIEW_OUT=dir LANG=ar THEME=dark SCALE=1.3 WIDTH=360 \
///   flutter test test/dev/intro_review_test.dart
///
/// LANG en (default) | ar · THEME light (default) | dark · SCALE the text
/// scale (default 1) · WIDTH / HEIGHT the phone in logical px (390 × 844).
final String? _out = Platform.environment['REVIEW_OUT'];
final String _lang = Platform.environment['LANG_CODE'] ?? Platform.environment['LANG']?.split(RegExp('[_.]')).first ?? 'en';
final bool _dark = Platform.environment['THEME'] == 'dark';
final double _scale = double.tryParse(Platform.environment['SCALE'] ?? '') ?? 1;
final double _width = double.tryParse(Platform.environment['WIDTH'] ?? '') ?? 390;
final double _height = double.tryParse(Platform.environment['HEIGHT'] ?? '') ?? 844;

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/cairo/Cairo-$weight.ttf'));
  }
  await loader.load();
  // The app's icons (Material Icons ship with the app; tests must load them).
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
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

void main() {
  testWidgets('first-launch review renders', (tester) async {
    final out = _out;
    if (out == null) return;
    Directory(out).createSync(recursive: true);
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesManager.init();
    await tester.runAsync(() async {
      await EasyLocalization.ensureInitialized();
      await _loadFonts();
    });
    tester.view
      ..physicalSize = Size(_width, _height)
      ..devicePixelRatio = 1
      // A notched phone's status bar and home indicator.
      ..padding = const FakeViewPadding(top: 47, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);

    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          fallbackLocale: const Locale('en'),
          startLocale: Locale(_lang),
          saveLocale: false,
          path: 'assets/translations',
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(_scale), platformBrightness: _dark ? Brightness.dark : Brightness.light),
              child: MaterialApp(
                navigatorKey: appKey,
                debugShowCheckedModeBanner: false,
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                theme: AppTheme.light(context),
                darkTheme: AppTheme.dark(context),
                themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
                home: const SplashScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && find.byType(SplashScreen).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 16));
    }

    final frames = <ui.Image>[];
    var clock = Duration.zero;
    Future<void> at(Duration time) async {
      while (clock < time) {
        await tester.pump(const Duration(milliseconds: 16));
        clock += const Duration(milliseconds: 16);
      }
      await tester.runAsync(() async {
        final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        frames.add(await render.toImage());
      });
    }

    Future<void> tapText(String key) async {
      await tester.tap(find.text(key.tr()));
      await tester.pump();
    }

    // Splash: falling, landing, letters, all in.
    for (final ms in [150, 450, 800, 1500]) {
      await at(Duration(milliseconds: ms));
    }
    // Into the intro (fades in after 2 s); page 1 at its best moment.
    await at(clock + const Duration(milliseconds: 3000));

    // A swipe held at a quarter, half and three quarters: the scenes
    // cross-fade and Zakio walks toward the next one (forward is leftward
    // in English, rightward in Arabic).
    final swipe = <ui.Image>[];
    final forward = _lang == 'ar' ? 1.0 : -1.0;
    final gesture = await tester.startGesture(tester.getCenter(find.byType(PageView)));
    for (var step = 0; step < 3; step++) {
      await gesture.moveBy(Offset(forward * _width / 4, 0));
      await at(clock + const Duration(milliseconds: 250));
      swipe.add(frames.removeLast());
    }
    await gesture.up();

    // The other pages, each at its best moment, then "Get Started".
    await at(clock + const Duration(milliseconds: 2400));
    await tapText('intro_next');
    await at(clock + const Duration(milliseconds: 4300));
    await tapText('intro_next');
    await at(clock + const Duration(milliseconds: 3600));
    await tapText('get_started');
    await at(clock + const Duration(milliseconds: 1500));

    final name = '${_lang}_${_dark ? 'dark' : 'light'}_x${_scale}_${_width.toInt()}';
    await tester.runAsync(() async {
      await _saveSheet('$out/first_launch_$name.png', frames);
      await _saveSheet('$out/swipe_$name.png', swipe);
    });
    await tester.pumpWidget(const SizedBox());
  });
}
