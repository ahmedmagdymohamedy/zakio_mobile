import 'package:flutter/material.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/presentation/widgets/clickable_widget.dart';

/// A square key with one icon — the app's icon button. Like every button it
/// stands on a lip and presses down with a haptic tick ([ClickableWidget]);
/// it wears the quiet second action's colours. A screen reader hears
/// [semanticLabel], so always give one.
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, required this.icon, required this.semanticLabel, required this.onTap});

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ClickableWidget(
      onTap: onTap,
      shadowColor: colors.secondaryLip,
      semanticLabel: semanticLabel,
      child: Container(
        width: AppDimens.parentTouchTarget,
        height: AppDimens.parentTouchTarget,
        decoration: BoxDecoration(
          color: colors.secondaryFace,
          borderRadius: BorderRadius.circular(AppDimens.radius),
          border: Border.all(color: colors.secondaryBorder, width: AppDimens.borderWidth),
        ),
        child: Icon(icon, size: _iconSize, color: colors.onSecondary),
      ),
    );
  }
}
