import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/core/resources/app_assets.dart';
import 'package:zakio/core/resources/app_languages.dart';
import 'package:zakio/dev/mascot_lab/mascot_lab_app.dart';

/// Developer-only entry point to review Zakio, the code-drawn mascot, on a
/// real phone (`.ai/rules/zakio_mascot.md`):
///
/// ```bash
/// flutter run -t lib/mascot_lab_main.dart
/// ```
///
/// No Firebase — just the mascot on the app's theme (light, or dark when the
/// phone is). Not reachable from `main.dart`, so it never ships.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: [for (final language in LanguageType.values) Locale(language.code)],
      path: AppAssets.localizationPath,
      fallbackLocale: Locale(LanguageType.english.code),
      child: const MascotLabApp(),
    ),
  );
}
