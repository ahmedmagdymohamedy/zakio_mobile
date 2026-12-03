import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zakio/app/app.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/pages/coming_soon/view/coming_soon_screen.dart';
import 'package:zakio/presentation/pages/intro/view/intro_screen.dart';
import 'package:zakio/presentation/widgets/app_icon_button.dart';

Future<void> _pumpIntro(WidgetTester tester, {Locale locale = const Locale('en')}) async {
  tester.view
    ..physicalSize = const Size(390, 844) * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      path: 'assets/translations',
      child: Builder(
        builder: (context) => MaterialApp(
          navigatorKey: appKey,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppTheme.light(context),
          home: const IntroScreen(),
        ),
      ),
    ),
  );
  // easy_localization loads its files for real (outside the fake clock);
  // Zakio never settles, so pump time instead of pumpAndSettle.
  for (var i = 0; i < 20 && find.byType(PageView).evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps long enough for a page to turn (the stage keeps animating).
Future<void> _settlePage(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesManager.init();
  });

  // One test per language: easy_localization keeps a language's loaded
  // files between tests, on a clock the next test can't run.
  testWidgets('Next, swipe, Skip and Get Started all move the parent through, and finish the intro for good', (tester) async {
    await _pumpIntro(tester);
    expect(find.text('Welcome to Zakio!'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // The music key: a screen reader can find and press it; it turns the music off and remembers.
    final semantics = tester.ensureSemantics();
    expect(tester.getSemantics(find.byType(AppIconButton)), isSemantics(label: 'Turn the music off', isButton: true, hasTapAction: true));
    await tester.tap(find.byType(AppIconButton));
    await tester.pump();
    expect(find.byIcon(Icons.music_off_rounded), findsOneWidget);
    expect(SharedPreferencesManager.isMusicMuted(), isTrue);
    expect(tester.getSemantics(find.byType(AppIconButton)), isSemantics(label: 'Turn the music on'));
    semantics.dispose();

    for (final title in ['Supercharge Their Mind', 'Grows With Your Child', 'Track Every Milestone']) {
      await tester.tap(find.text('Next'));
      await _settlePage(tester);
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    // Skip has faded out and no longer takes taps.
    final skip = tester.widget<IgnorePointer>(find.ancestor(of: find.text('Skip'), matching: find.byType(IgnorePointer)).first);
    expect(skip.ignoring, isTrue);

    await tester.tap(find.text('Get Started'));
    await _settlePage(tester);
    expect(SharedPreferencesManager.hasSeenIntro(), isTrue);
    expect(find.byType(ComingSoonScreen), findsOneWidget);

    // The temporary hand-off screen replays the introduction.
    await tester.tap(find.text('Watch the introduction again'));
    await _settlePage(tester);
    expect(find.text('Welcome to Zakio!'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await _settlePage(tester);
    expect(find.text('Supercharge Their Mind'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await _settlePage(tester);
    expect(find.byType(ComingSoonScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('in Arabic the pages read right to left', (tester) async {
    await _pumpIntro(tester, locale: const Locale('ar'));
    // Looked up by key — no Arabic is written into files.
    expect(StringKeys.introWelcomeTitle.tr(), isNot('Welcome to Zakio!'));
    expect(find.text(StringKeys.introWelcomeTitle.tr()), findsOneWidget);
    // Swiping toward the right moves forward in a right-to-left language.
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await _settlePage(tester);
    expect(find.text(StringKeys.introMindTitle.tr()), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
