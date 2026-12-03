import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/app_fonts.dart';
import 'package:zakio/presentation/pages/intro/intro_pages.dart';

/// One intro page's words: a bold headline and a short subtitle, centred.
/// It scrolls rather than clip when the text is set very large.
class IntroPageText extends StatelessWidget {
  const IntroPageText({super.key, required this.page});

  final IntroPage page;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          Text(
            page.titleKey.tr(),
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, fontFamily: AppFonts.headersFont(context), height: 1.25),
          ),
          const SizedBox(height: 12),
          Text(
            page.subtitleKey.tr(),
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: context.appColors.textSecondary, height: 1.45),
          ),
        ],
      ),
    );
  }
}
