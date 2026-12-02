import 'package:flutter/material.dart';
import 'package:zakio/app/app_theme.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/core/resources/app_fonts.dart';
import 'package:zakio/presentation/widgets/clickable_widget.dart';

/// What a button means; its colours come from the theme (`AppThemeColors`).
enum AppButtonStyle {
  /// The main action of a screen: purple on the brand purple's lip.
  primary,

  /// The quiet second action (cancel, back, later): an outlined key.
  secondary,
}

/// The app's one button: a chunky 3D key built on [ClickableWidget] that sinks
/// onto its lip with a haptic tick when pressed.
///
/// Pass `onTap: null` to disable it, or `isLoading: true` to show a loader and ignore taps.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final AppButtonStyle style;
  final double height;
  final double width;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.style = AppButtonStyle.primary,
    this.height = AppDimens.buttonHeight,
    this.width = double.infinity,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final _ButtonLook look = _ButtonLook.of(context.appColors, onTap == null ? null : style);
    final Color? border = look.border;

    return ClickableWidget(
      onTap: isLoading ? null : onTap,
      shadowColor: look.lip,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: look.face,
          borderRadius: BorderRadius.circular(AppDimens.radius),
          border: border == null ? null : Border.all(color: border, width: AppDimens.borderWidth),
        ),
        child: Center(
          child: isLoading
              ? SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: look.label),
                )
              : Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: look.label,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppFonts.titlesFont(context),
                  ),
                ),
        ),
      ),
    );
  }
}

/// A button's colours for one [AppButtonStyle] (null = disabled), taken
/// from the theme.
class _ButtonLook {
  const _ButtonLook(this.face, this.lip, this.label, [this.border]);

  final Color face;
  final Color lip;
  final Color label;
  final Color? border;

  factory _ButtonLook.of(AppThemeColors c, AppButtonStyle? style) => switch (style) {
    AppButtonStyle.primary => _ButtonLook(c.primaryFace, c.primaryLip, c.onPrimary),
    AppButtonStyle.secondary => _ButtonLook(c.secondaryFace, c.secondaryLip, c.onSecondary, c.secondaryBorder),
    null => _ButtonLook(c.disabledFace, c.disabledLip, c.onDisabled),
  };
}
