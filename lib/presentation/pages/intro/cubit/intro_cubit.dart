import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/managers/analytics_manager.dart';
import 'package:zakio/core/managers/audio_manager.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/presentation/pages/intro/cubit/state/intro_state.dart';

/// The introduction's logic: which page is on screen, its calm background
/// music (fading in now, out when it ends), the drop-off analytics (each page
/// viewed, the time spent on it, where Skip was tapped, "Get Started"), and
/// remembering it is done (1_introduction).
class IntroCubit extends Cubit<IntroState> {
  IntroCubit() : super(IntroState(isMusicMuted: AudioManager.isMusicMuted)) {
    _lifecycle = AppLifecycleListener(onHide: _timeOnPage.stop, onShow: _timeOnPage.start);
    _timeOnPage.start();
    AnalyticsManager.introScreenViewed(_screen);
    AudioManager.playMusic(AppMusic.introduction);
  }

  static IntroCubit get(BuildContext context) => BlocProvider.of<IntroCubit>(context);

  /// Time on the current page — paused while the app is in the background.
  final Stopwatch _timeOnPage = Stopwatch();
  late final AppLifecycleListener _lifecycle;

  /// The current page as analytics counts it: from 1.
  int get _screen => state.page + 1;

  void onPageChanged(int page) {
    if (page == state.page || state.isFinishing) return;
    _logTimeOnPage();
    emit(state.copyWith(page: page));
    AnalyticsManager.introScreenViewed(_screen);
  }

  Future<void> toggleMusic() async {
    final isMuted = !state.isMusicMuted;
    emit(state.copyWith(isMusicMuted: isMuted));
    await AudioManager.setMusicMuted(isMuted);
  }

  Future<void> skip() => _finish(isSkip: true);

  Future<void> getStarted() => _finish(isSkip: false);

  Future<void> _finish({required bool isSkip}) async {
    if (state.isFinishing) return;
    emit(state.copyWith(isFinishing: true));
    // The music fades out while the next screen comes in.
    AudioManager.stopMusic();
    _logTimeOnPage();
    isSkip ? AnalyticsManager.introSkipped(_screen) : AnalyticsManager.introGetStarted();
    // A failed save is logged by the manager; the parent moves on anyway.
    await SharedPreferencesManager.setIntroSeen();
    if (isClosed) return;
    emit(state.copyWith(isFinished: true));
  }

  void _logTimeOnPage() {
    AnalyticsManager.introScreenTime(_screen, _timeOnPage.elapsed);
    _timeOnPage
      ..reset()
      ..start();
  }

  @override
  Future<void> close() {
    // Leaving without finishing (the back gesture on page 1) ends it too.
    if (!state.isFinishing) AudioManager.stopMusic();
    _lifecycle.dispose();
    return super.close();
  }
}
