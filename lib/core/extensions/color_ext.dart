import 'dart:ui';
import 'package:zakio/core/resources/app_colors.dart';

extension ColorExt on Color {
  /// Readable text on this colour. A transparent colour shows the dark app
  /// background through it, so it gets light text too.
  Color getForegroundColorBasedOnBackgroundColor() {
    if (a == 0.0) return AppColors.textPrimary;
    return computeLuminance() > 0.3 ? AppColors.background : AppColors.textPrimary;
  }
}
