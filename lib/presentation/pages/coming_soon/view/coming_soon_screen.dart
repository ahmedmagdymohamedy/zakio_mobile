import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/core/resources/app_fonts.dart';
import 'package:zakio/core/resources/app_routes.dart';
import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/pages/intro/view/intro_screen.dart';
import 'package:zakio/presentation/widgets/app_button.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scenes.dart';

/// TEMPORARY — stands in for sign-in and the parent's home until the
/// Authentication feature (`user_stories/2_authentication`) is built: Zakio
/// in his welcome scene, "Coming soon", and a way to watch the
/// introduction again. Delete it when sign-in exists.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadding),
          child: Column(
            children: [
              const Expanded(
                child: ExcludeSemantics(child: ZakioStage(scenes: [ZakioScenes.welcome])),
              ),
              Text(
                StringKeys.comingSoonTitle.tr(),
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, fontFamily: AppFonts.headersFont(context)),
              ),
              const SizedBox(height: 8),
              Text(
                StringKeys.comingSoonSubtitle.tr(),
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(color: context.appColors.textSecondary),
              ),
              const SizedBox(height: 28),
              AppButton(
                text: StringKeys.comingSoonReplayIntro.tr(),
                style: AppButtonStyle.secondary,
                onTap: () => AppRouter.pushReplacement(const IntroScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
