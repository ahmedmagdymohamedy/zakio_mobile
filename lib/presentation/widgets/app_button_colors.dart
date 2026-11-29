import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:zakio/core/resources/app_colors.dart';

/// The colours of one [AppButton] look: the face, the darker lip it stands
/// on, the label, and an optional outline. A colour means the same thing on
/// every screen (`.ai/rules/design_guidelines.md`).
@immutable
class AppButtonColors {
  final Color face;
  final Color lip;
  final Color label;
  final Color? border;

  const AppButtonColors({
    required this.face,
    required this.lip,
    required this.label,
    this.border,
  });

  /// The main action of a screen: brand purple, standing on the brand's own
  /// darker purple.
  static const AppButtonColors primary = AppButtonColors(
    face: AppColors.primary,
    lip: AppColors.primaryLip,
    label: AppColors.textPrimary,
  );

  /// The quiet second action (cancel, back, "later"): an outlined dark key.
  static const AppButtonColors secondary = AppButtonColors(
    face: AppColors.surface,
    lip: AppColors.border,
    label: AppColors.textPrimary,
    border: AppColors.border,
  );

  /// Applied automatically when the button has no `onTap`.
  static const AppButtonColors disabled = AppButtonColors(
    face: AppColors.disabled,
    lip: AppColors.disabledLip,
    label: AppColors.textMuted,
  );
}
