import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/dev/mascot_lab/mascot_lab_screen.dart';

/// The mascot lab's app: the app's real themes (light, or dark when the
/// phone is), one screen.
class MascotLabApp extends StatelessWidget {
  const MascotLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zakio Lab',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light(context),
      darkTheme: AppTheme.dark(context),
      themeMode: AppTheme.mode,
      home: const MascotLabScreen(),
    );
  }
}
