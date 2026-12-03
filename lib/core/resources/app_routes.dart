import 'package:zakio/app/app.dart';
import 'package:flutter/cupertino.dart';
import 'package:zakio/core/resources/app_constants.dart';

/// How a new screen comes in.
enum AppRouteTransition {
  /// The platform's slide (the default).
  slide,

  /// A cross-fade — for the splash handing over to the first screen.
  fade,
}

/// static function to navigate with on PageRoute Type.
/// to change it any time you need.

class AppRouter {
  static void logEventOnScreenNavigated(Widget pageWidget) {
    // Log navigat event.
  }

  static PageRoute<T> getPageRoute<T>(Widget pageWidget, {AppRouteTransition transition = AppRouteTransition.slide}) {
    logEventOnScreenNavigated(pageWidget);
    return switch (transition) {
      AppRouteTransition.slide => CupertinoPageRoute(
        builder: (context) => pageWidget,
      ),
      AppRouteTransition.fade => PageRouteBuilder(
        transitionDuration: AppConstants.fadeRouteDuration,
        reverseTransitionDuration: AppConstants.fadeRouteDuration,
        pageBuilder: (context, animation, secondaryAnimation) => pageWidget,
        transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut, reverseCurve: Curves.easeIn),
          child: child,
        ),
      ),
    };
  }

  static Future<T?> push<T>(Widget child) => Navigator.push(
    appContext,
    getPageRoute<T>(child),
  );

  static Future<T?> pushReplacement<T>(Widget child, {AppRouteTransition transition = AppRouteTransition.slide}) => Navigator.pushReplacement(
    appContext,
    getPageRoute<T>(child, transition: transition),
  );

  static Future<T?> pushAndRemoveUntil<T>(Widget child, bool Function(Route<dynamic>) predicate) => Navigator.pushAndRemoveUntil(
    appContext,
    getPageRoute<T>(child),
    predicate,
  );
}
