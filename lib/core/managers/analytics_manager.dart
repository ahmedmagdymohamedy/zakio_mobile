import 'package:zakio/core/managers/logger_manager.dart';

/// The app's one place for product analytics events: every event name and
/// parameter lives here, so the backend can change without touching a screen.
///
/// No analytics service is connected yet — events go to the debug log only.
/// Which service to use is the owner's decision (a children's app: Google
/// Play's Families policy and Apple's Kids category limit third-party
/// analytics). Never send personal data or anything about a child.
abstract final class AnalyticsManager {
  static const String _introScreenViewed = "intro_screen_viewed";
  static const String _introScreenTime = "intro_screen_time";
  static const String _introSkipped = "intro_skipped";
  static const String _introGetStarted = "intro_get_started";

  static const String _screenNumber = "screen_number";
  static const String _seconds = "seconds";

  /// An intro page came into view; [screen] counts from 1.
  static void introScreenViewed(int screen) => _log(_introScreenViewed, {_screenNumber: screen});

  /// How long the parent stayed on intro page [screen] before leaving it.
  static void introScreenTime(int screen, Duration time) => _log(_introScreenTime, {_screenNumber: screen, _seconds: time.inMilliseconds / 1000});

  /// The parent tapped Skip on intro page [screen].
  static void introSkipped(int screen) => _log(_introSkipped, {_screenNumber: screen});

  /// The parent tapped "Get Started" on the last intro page.
  static void introGetStarted() => _log(_introGetStarted, const {});

  static void _log(String event, Map<String, Object> parameters) => LoggerManager.debug("analytics • $event $parameters");
}
