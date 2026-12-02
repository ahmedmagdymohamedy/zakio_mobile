import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/presentation/general_cubit/app_data_cubit/app_data_cubit.dart';
import 'package:zakio/presentation/pages/splash/view/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// here the start of your material app.

/// i useing native navigator with no plugens
/// and you can use static navigators functions inside AppRouter
/// class to navigat with only one PageRoute way and change it any
/// time you need

/// Any generic cubit or bloc add it here please.

// to get current context from any where
final GlobalKey<NavigatorState> appKey = GlobalKey<NavigatorState>();
BuildContext get appContext => appKey.currentContext!;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppDataCubit>(
          create: (BuildContext context) => AppDataCubit(),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        title: "Zakio",
        // The whole look comes from AppTheme: light by default, dark when the
        // phone is in dark mode.
        theme: AppTheme.light(context),
        darkTheme: AppTheme.dark(context),
        themeMode: AppTheme.mode,
        // System-bar icons that read on the current theme, app bar or not.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.systemUiOverlayStyle(Theme.of(context).brightness),
          child: child ?? const SizedBox.shrink(),
        ),
        home: const SplashScreen(),
        navigatorKey: appKey,
      ),
    );
  }
}
