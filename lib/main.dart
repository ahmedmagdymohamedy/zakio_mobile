import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/app/app.dart';
import 'package:zakio/app/app_initialization.dart';
import 'package:zakio/core/resources/app_assets.dart';
import 'package:zakio/core/resources/app_languages.dart';

/// The app's one entry point: `flutter run` / `flutter build` use it by
/// default. There are no environments (flavors) for now.
Future<void> main() async {
  await AppInitialization.init();

  runApp(
    EasyLocalization(
      supportedLocales: [for (final language in LanguageType.values) Locale(language.code)],
      path: AppAssets.localizationPath,
      fallbackLocale: Locale(LanguageType.english.code),
      child: const MyApp(),
    ),
  );
}
