import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/app/app_theme.dart';

extension BuildContextExt on BuildContext {
  bool get isArabic => locale.languageCode == "ar";

  double get deviceWidth => MediaQuery.of(this).size.width;

  /// The theme's colours by meaning (`AppThemeColors`) — the only way a
  /// widget gets a colour. Falls back to the light / dark set by brightness
  /// when a theme without them is above (a bare test app).
  AppThemeColors get appColors {
    final ThemeData theme = Theme.of(this);
    return theme.extension<AppThemeColors>() ?? (theme.brightness == Brightness.dark ? AppThemeColors.dark : AppThemeColors.light);
  }
}
