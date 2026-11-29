import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/dev/mascot_lab/mascot_lab_screen.dart';

/// The mascot lab's app: the real dark theme, one screen.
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
      theme: getAppTheme(context),
      home: const MascotLabScreen(),
    );
  }
}
