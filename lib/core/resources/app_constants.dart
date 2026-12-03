/// ignore hard code on the app by using this file to set
/// some const settings (like number of digets on otp)
library;

abstract class AppConstants {
  /// How long a clickable takes to sink when pressed and to rise again.
  static const Duration pressDuration = Duration(milliseconds: 150);

  /// The splash stays at least this long, so the app never flashes past it
  /// (1_introduction, US-01).
  static const Duration splashMinDuration = Duration(seconds: 2);

  /// A screen that fades into the next one (the splash into where it routes).
  static const Duration fadeRouteDuration = Duration(milliseconds: 400);

  /// One intro page sliding to the next after "Next".
  static const Duration introPageTurnDuration = Duration(milliseconds: 380);

  /// The intro's controls changing: Skip fading, "Next" growing into "Get Started".
  static const Duration introControlsDuration = Duration(milliseconds: 300);

  /// The pagination dots stretching to the current page.
  static const Duration pageDotsDuration = Duration(milliseconds: 250);

  /// Background music: quiet enough never to take attention (0…1).
  static const double musicVolume = 0.3;

  /// How slowly background music rises when it starts, and when the app
  /// comes back or the parent turns it on again.
  static const Duration musicFadeIn = Duration(milliseconds: 2500);
  static const Duration musicResumeFadeIn = Duration(milliseconds: 1200);

  /// How slowly it falls away when its flow ends, and when it is muted.
  static const Duration musicFadeOut = Duration(milliseconds: 1500);
  static const Duration musicMuteFade = Duration(milliseconds: 500);
}
