import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/app_dimens.dart';

/// The app's one tap feedback: the child stands [AppDimens.pressDepth] above
/// a lip and sinks onto it when pressed, with a light haptic tick. Every
/// tappable thing in the app goes through it (`.ai/rules/design_guidelines.md`).
class ClickableWidget extends StatefulWidget {
  final Widget child;

  /// When null the widget is disabled: no press animation and no haptics.
  final VoidCallback? onTap;

  /// The lip under the child — a darker shade of the child's own colour.
  /// Without one, the theme's default lip.
  final Color? shadowColor;

  /// Must match the child's corners so the lip follows its shape.
  final double borderRadius;

  /// What a screen reader says for it, when its child has no words (an icon).
  final String? semanticLabel;

  const ClickableWidget({
    super.key,
    required this.child,
    required this.onTap,
    this.shadowColor,
    this.borderRadius = AppDimens.radius,
    this.semanticLabel,
  });

  @override
  State<ClickableWidget> createState() => _ClickableWidgetState();
}

class _ClickableWidgetState extends State<ClickableWidget> {
  static const double gap = AppDimens.pressDepth;
  double offsetY = -gap;

  void _onTapDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    setState(() {
      offsetY = 0;
    });
  }

  void _onTapUp(TapUpDetails details) {
    HapticFeedback.lightImpact();
    setState(() {
      offsetY = -gap;
    });
  }

  void _onTapCancel() {
    HapticFeedback.lightImpact();
    setState(() {
      offsetY = -gap;
    });
  }

  @override
  void didUpdateWidget(covariant ClickableWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If it gets disabled mid-press (e.g. starts loading), don't stay pressed.
    if (widget.onTap == null) offsetY = -gap;
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: isEnabled ? _onTapDown : null,
        onTapUp: isEnabled ? _onTapUp : null,
        onTapCancel: isEnabled ? _onTapCancel : null,
        onTap: widget.onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: widget.shadowColor ?? context.appColors.lip,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                ),
              ),
            ),
            AnimatedContainer(
              duration: AppConstants.pressDuration,
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(0, offsetY, 0),
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}
