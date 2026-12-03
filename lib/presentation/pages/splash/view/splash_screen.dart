import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/resources/app_routes.dart';
import 'package:zakio/presentation/pages/coming_soon/view/coming_soon_screen.dart';
import 'package:zakio/presentation/pages/intro/view/intro_screen.dart';
import 'package:zakio/presentation/pages/splash/cubit/splash_cubit.dart';
import 'package:zakio/presentation/pages/splash/cubit/start_destination.dart';
import 'package:zakio/presentation/pages/splash/cubit/state/splash_state.dart';
import 'package:zakio/presentation/pages/splash/widgets/splash_logo.dart';

/// The branded splash: Zakio drops in over the ZAKIO wordmark on the theme's
/// background (the same colour as the phone's launch screen, so nothing
/// flashes), then fades into wherever the parent belongs.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit(),
      child: BlocListener<SplashCubit, SplashState>(
        listenWhen: (previous, current) => previous.destination == null && current.destination != null,
        listener: (context, state) => _open(state.destination!),
        child: const Scaffold(
          body: Center(child: SplashLogo()),
        ),
      ),
    );
  }

  /// Sign-in and the parent's home are not built yet: both hand over to the
  /// temporary coming-soon screen.
  static void _open(StartDestination destination) {
    final Widget screen = switch (destination) {
      StartDestination.introduction => const IntroScreen(),
      StartDestination.authentication || StartDestination.home => const ComingSoonScreen(),
    };
    AppRouter.pushReplacement(screen, transition: AppRouteTransition.fade);
  }
}
