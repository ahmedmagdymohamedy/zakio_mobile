import 'package:flutter/material.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/core/resources/app_fonts.dart';
import 'package:zakio/presentation/widgets/app_button_colors.dart';
import 'package:zakio/presentation/widgets/clickable_widget.dart';

/// The app's one button: a chunky 3D key built on [ClickableWidget] that sinks
/// onto its lip with a haptic tick when pressed.
///
/// Pass `onTap: null` to disable it, or `isLoading: true` to show a loader and ignore taps.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final AppButtonColors colors;
  final double height;
  final double width;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.colors = AppButtonColors.primary,
    this.height = AppDimens.buttonHeight,
    this.width = double.infinity,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final AppButtonColors look = onTap == null ? AppButtonColors.disabled : colors;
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
