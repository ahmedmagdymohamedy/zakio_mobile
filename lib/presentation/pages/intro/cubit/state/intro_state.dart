import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:zakio/presentation/pages/intro/intro_pages.dart';

part 'intro_state.freezed.dart';

@freezed
abstract class IntroState with _$IntroState {
  const IntroState._();

  const factory IntroState({
    /// The page on screen, from 0.
    @Default(0) int page,

    /// Skip or "Get Started" was tapped: further taps are ignored.
    @Default(false) bool isFinishing,

    /// The introduction is done and saved: time to go to sign-in.
    @Default(false) bool isFinished,

    /// The parent turned the background music off (remembered on the phone).
    @Default(false) bool isMusicMuted,
  }) = _IntroState;

  bool get isLastPage => page == IntroPages.count - 1;
}
