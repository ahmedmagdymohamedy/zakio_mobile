import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/presentation/pages/intro/cubit/intro_cubit.dart';
import 'package:zakio/presentation/pages/intro/intro_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesManager.init();
  });

  test('pages move on, and the last one is known', () async {
    final cubit = IntroCubit();
    expect(cubit.state.page, 0);
    expect(cubit.state.isLastPage, isFalse);
    cubit.onPageChanged(IntroPages.count - 1);
    expect(cubit.state.isLastPage, isTrue);
    await cubit.close();
  });

  test('Skip saves that the introduction was seen and finishes', () async {
    final cubit = IntroCubit();
    expect(SharedPreferencesManager.hasSeenIntro(), isFalse);
    await cubit.skip();
    expect(SharedPreferencesManager.hasSeenIntro(), isTrue);
    expect(cubit.state.isFinished, isTrue);
    await cubit.close();
  });

  test('"Get Started" finishes once, however many taps', () async {
    final cubit = IntroCubit()..onPageChanged(IntroPages.count - 1);
    final emitted = <bool>[];
    final subscription = cubit.stream.listen((state) => emitted.add(state.isFinished));
    await Future.wait([cubit.getStarted(), cubit.getStarted(), cubit.skip()]);
    await Future<void>.delayed(Duration.zero);
    expect(emitted.where((isFinished) => isFinished), hasLength(1));
    expect(SharedPreferencesManager.hasSeenIntro(), isTrue);
    await subscription.cancel();
    await cubit.close();
  });

  test('once finishing, page changes are ignored', () async {
    final cubit = IntroCubit();
    await cubit.skip();
    cubit.onPageChanged(2);
    expect(cubit.state.page, 0);
    await cubit.close();
  });

  test('the music key remembers the parent turned the music off', () async {
    final cubit = IntroCubit();
    expect(cubit.state.isMusicMuted, isFalse);
    await cubit.toggleMusic();
    expect(cubit.state.isMusicMuted, isTrue);
    expect(SharedPreferencesManager.isMusicMuted(), isTrue);
    await cubit.close();
    // The next introduction starts muted.
    final next = IntroCubit();
    expect(next.state.isMusicMuted, isTrue);
    await next.close();
  });
}
