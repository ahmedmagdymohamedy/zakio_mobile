import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zakio/core/managers/audio_manager.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/core/resources/app_constants.dart';

/// Records every call, and plays nothing.
class _FakePlayer implements MusicPlayer {
  final List<String> calls = [];
  final List<double> volumes = [];

  int count(String call) => calls.where((c) => c == call).length;

  double get volume => volumes.isEmpty ? 0 : volumes.last;

  @override
  Future<void> load(String asset) async => calls.add('load');

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> stop() async => calls.add('stop');
}

/// Lets fake time pass in small steps, as frames would.
Future<void> _wait(WidgetTester tester, Duration time) async {
  for (var left = time; left > Duration.zero; left -= const Duration(milliseconds: 20)) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

const Duration _settle = Duration(milliseconds: 300);

void _lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void main() {
  late _FakePlayer player;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesManager.init();
  });

  testWidgets('the music fades in slowly to its quiet level', (tester) async {
    AudioManager.debugUse(player = _FakePlayer());
    AudioManager.playMusic(AppMusic.introduction);
    await _wait(tester, AppConstants.musicFadeIn ~/ 2);
    expect(player.calls, ['load', 'resume']);
    expect(player.volume, inExclusiveRange(0.05, AppConstants.musicVolume));

    await _wait(tester, AppConstants.musicFadeIn ~/ 2 + _settle);
    expect(player.volume, closeTo(AppConstants.musicVolume, 1e-9));
    // It only ever rose, from silence — no jump.
    expect(player.volumes.first, 0);
    for (var i = 1; i < player.volumes.length; i++) {
      expect(player.volumes[i], greaterThanOrEqualTo(player.volumes[i - 1]));
      expect(player.volumes[i] - player.volumes[i - 1], lessThan(0.02));
    }
  });

  testWidgets('leaving the app pauses it at once; coming back fades it in again', (tester) async {
    AudioManager.debugUse(player = _FakePlayer());
    AudioManager.playMusic(AppMusic.introduction);
    await _wait(tester, AppConstants.musicFadeIn + _settle);

    _lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
    await tester.pump();
    expect(player.calls.last, 'pause');
    final volumeCalls = player.volumes.length;
    await _wait(tester, const Duration(seconds: 2));
    expect(player.volumes.length, volumeCalls, reason: 'nothing plays while the app is away');

    _lifecycle(tester, [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await _wait(tester, const Duration(milliseconds: 200));
    expect(player.calls.last, 'resume');
    expect(player.volume, lessThan(AppConstants.musicVolume / 2), reason: 'it comes back softly');
    await _wait(tester, AppConstants.musicResumeFadeIn + _settle);
    expect(player.volume, closeTo(AppConstants.musicVolume, 1e-9));
  });

  testWidgets('pressing home in the middle of fading in still pauses at once', (tester) async {
    AudioManager.debugUse(player = _FakePlayer());
    AudioManager.playMusic(AppMusic.introduction);
    await _wait(tester, const Duration(milliseconds: 600));
    _lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    await tester.pump();
    expect(player.calls.last, 'pause');
    final volumeCalls = player.volumes.length;
    await _wait(tester, AppConstants.musicFadeIn);
    expect(player.volumes.length, volumeCalls);
    _lifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await _wait(tester, AppConstants.musicResumeFadeIn + _settle);
  });

  testWidgets('when the flow ends it falls away from where it is, then stops', (tester) async {
    AudioManager.debugUse(player = _FakePlayer());
    AudioManager.playMusic(AppMusic.introduction);
    // Skip, halfway through the fade-in.
    await _wait(tester, AppConstants.musicFadeIn ~/ 2);
    final level = player.volume;
    AudioManager.stopMusic();
    await _wait(tester, const Duration(milliseconds: 100));
    expect(player.volume, lessThanOrEqualTo(level));
    expect(player.count('stop'), 0, reason: 'it fades before it stops');

    await _wait(tester, AppConstants.musicFadeOut + _settle);
    expect(player.volume, 0);
    expect(player.calls.last, 'stop');
  });

  testWidgets('muting fades it out and pauses; unmuting brings it back', (tester) async {
    AudioManager.debugUse(player = _FakePlayer());
    AudioManager.playMusic(AppMusic.introduction);
    await _wait(tester, AppConstants.musicFadeIn + _settle);

    // Not awaited: its fade only moves as the fake clock is pumped.
    unawaited(AudioManager.setMusicMuted(true));
    await _wait(tester, AppConstants.musicMuteFade + _settle);
    expect(player.volume, 0);
    expect(player.calls.last, 'pause');
    expect(SharedPreferencesManager.isMusicMuted(), isTrue);

    unawaited(AudioManager.setMusicMuted(false));
    await _wait(tester, AppConstants.musicResumeFadeIn + _settle);
    expect(player.calls.last, 'resume');
    expect(player.volume, closeTo(AppConstants.musicVolume, 1e-9));
    expect(player.count('load'), 1);
  });

  testWidgets('a parent who muted it never hears it start', (tester) async {
    await SharedPreferencesManager.setMusicMuted(true);
    AudioManager.debugUse(player = _FakePlayer());
    AudioManager.playMusic(AppMusic.introduction);
    await _wait(tester, AppConstants.musicFadeIn);
    expect(player.calls, isEmpty);
  });
}
