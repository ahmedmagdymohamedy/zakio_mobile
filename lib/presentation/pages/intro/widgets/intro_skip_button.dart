import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/pages/intro/cubit/intro_cubit.dart';
import 'package:zakio/presentation/pages/intro/cubit/state/intro_state.dart';

/// "Skip", at the top end corner of every page but the last; it fades away
/// on the last page, where "Get Started" takes over.
class IntroSkipButton extends StatelessWidget {
  const IntroSkipButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<IntroCubit, IntroState, bool>(
      selector: (state) => !state.isLastPage && !state.isFinishing,
      builder: (context, isShown) => AnimatedOpacity(
        opacity: isShown ? 1 : 0,
        duration: AppConstants.introControlsDuration,
        child: IgnorePointer(
          ignoring: !isShown,
          child: ExcludeSemantics(
            excluding: !isShown,
            child: TextButton(
              onPressed: IntroCubit.get(context).skip,
              child: Text(StringKeys.introSkip.tr()),
            ),
          ),
        ),
      ),
    );
  }
}
