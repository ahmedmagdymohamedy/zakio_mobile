import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/core/resources/string_keys.dart';

/// Pagination dots: one per page, the [current] one stretched into a pill in
/// the primary colour. A screen reader hears "Page 2 of 4".
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  static const double _dot = 8;
  static const double _currentWidth = 24;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: StringKeys.pageOf.tr(args: ['${current + 1}', '$count']),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: AppConstants.pageDotsDuration,
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: _gap / 2),
                width: i == current ? _currentWidth : _dot,
                height: _dot,
                decoration: BoxDecoration(
                  color: i == current ? colors.primaryFace : colors.border,
                  borderRadius: BorderRadius.circular(_dot / 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
