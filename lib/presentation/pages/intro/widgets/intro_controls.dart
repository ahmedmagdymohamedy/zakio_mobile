import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/pages/intro/cubit/intro_cubit.dart';
import 'package:zakio/presentation/pages/intro/cubit/state/intro_state.dart';
import 'package:zakio/presentation/pages/intro/intro_pages.dart';
import 'package:zakio/presentation/widgets/app_button.dart';
import 'package:zakio/presentation/widgets/page_dots.dart';

/// The intro's bottom: the pagination dots, and "Next" at the bottom end
/// corner — which grows into a full-width "Get Started" on the last page.
class IntroControls extends StatelessWidget {
  const IntroControls({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IntroCubit, IntroState>(
      buildWhen: (previous, current) => previous.page != current.page || previous.isFinishing != current.isFinishing,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PageDots(count: IntroPages.count, current: state.page),
          const SizedBox(height: 20),
          _ActionButton(isLastPage: state.isLastPage, isFinishing: state.isFinishing, onNext: onNext),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.isLastPage, required this.isFinishing, required this.onNext});

  final bool isLastPage;
  final bool isFinishing;
  final VoidCallback onNext;

  /// "Next" is a compact key; "Get Started" spans the screen.
  static const double _nextWidth = 140;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => AnimatedAlign(
        alignment: isLastPage ? AlignmentDirectional.center : AlignmentDirectional.centerEnd,
        duration: AppConstants.introControlsDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          width: isLastPage ? box.maxWidth : _nextWidth,
          duration: AppConstants.introControlsDuration,
          curve: Curves.easeOutBack,
          child: AppButton(
            text: (isLastPage ? StringKeys.getStarted : StringKeys.introNext).tr(),
            isLoading: isFinishing,
            onTap: isLastPage ? IntroCubit.get(context).getStarted : onNext,
          ),
        ),
      ),
    );
  }
}
