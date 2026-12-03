import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/data/firebase/managers/auth_manager.dart';
import 'package:zakio/presentation/pages/splash/cubit/start_destination.dart';
import 'package:zakio/presentation/pages/splash/cubit/state/splash_state.dart';

/// Decides where the app opens while the splash shows, and lets it leave no
/// sooner than [AppConstants.splashMinDuration] (1_introduction, US-01).
class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashState()) {
    // Runs on its own; the screen listens for the destination it emits.
    unawaited(_decide());
  }

  static SplashCubit get(BuildContext context) => BlocProvider.of<SplashCubit>(context);

  Future<void> _decide() async {
    final shown = Stopwatch()..start();
    // Both checks read the phone only — no network — so the splash never waits on it.
    final destination = StartDestination.resolve(
      hasSeenIntro: SharedPreferencesManager.hasSeenIntro(),
      isSignedIn: AuthManager.isSignedIn,
    );
    final left = AppConstants.splashMinDuration - shown.elapsed;
    if (left > Duration.zero) await Future<void>.delayed(left);
    if (isClosed) return;
    emit(state.copyWith(destination: destination));
  }
}
