import 'dart:ui';
import 'package:zakio/core/resources/app_colors.dart';

extension ColorExt on Color {
  /// Readable text on this colour, whatever the theme: the light theme's
  /// ink on a light colour, the dark theme's on a dark one. A transparent
  /// colour has no answer of its own, so it gets [fallback].
  Color getForegroundColorBasedOnBackgroundColor({Color fallback = AppColors.lightTextPrimary}) {
    if (a == 0.0) return fallback;
    return computeLuminance() > 0.3 ? AppColors.lightTextPrimary : AppColors.darkTextPrimary;
  }
}
