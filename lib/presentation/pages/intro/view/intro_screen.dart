import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/core/resources/app_dimens.dart';
import 'package:zakio/core/resources/app_routes.dart';
import 'package:zakio/presentation/pages/coming_soon/view/coming_soon_screen.dart';
import 'package:zakio/presentation/pages/intro/cubit/intro_cubit.dart';
import 'package:zakio/presentation/pages/intro/cubit/state/intro_state.dart';
import 'package:zakio/presentation/pages/intro/intro_pages.dart';
import 'package:zakio/presentation/pages/intro/widgets/intro_controls.dart';
import 'package:zakio/presentation/pages/intro/widgets/intro_music_button.dart';
import 'package:zakio/presentation/pages/intro/widgets/intro_page_text.dart';
import 'package:zakio/presentation/pages/intro/widgets/intro_skip_button.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scenes.dart';

/// The first-time introduction for parents (1_introduction, US-02 … US-07):
/// four pages, each a scene Zakio plays in with a headline and a subtitle.
/// Swipe, "Next", "Skip" or the back gesture move through them; "Get
/// Started" on the last page — or Skip — finishes it for good.
///
/// One Zakio and one stage sit behind the swipeable words, so Zakio moves
/// along from scene to scene as the pages turn.
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => IntroCubit(),
      child: const _IntroView(),
    );
  }
}

class _IntroView extends StatefulWidget {
  const _IntroView();

  @override
  State<_IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<_IntroView> {
  final PageController _pages = PageController();

  /// The page position as it slides (1.5 = halfway to the third page) — drives the stage.
  final ValueNotifier<double> _position = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _pages.addListener(_onScroll);
  }

  void _onScroll() {
    if (_pages.hasClients && _pages.position.haveDimensions) _position.value = _pages.page ?? 0;
  }

  void _turn({required bool forward}) {
    forward ? _pages.nextPage(duration: AppConstants.introPageTurnDuration, curve: Curves.easeInOutCubic) : _pages.previousPage(duration: AppConstants.introPageTurnDuration, curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _pages
      ..removeListener(_onScroll)
      ..dispose();
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsetsDirectional.only(start: AppDimens.screenPadding, top: 8),
              child: Row(
                children: [IntroMusicButton(), Spacer(), IntroSkipButton()],
              ),
            ),
            Expanded(
              child: _StagedPages(pages: _pages, position: _position),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppDimens.screenPadding, 12, AppDimens.screenPadding, AppDimens.screenPadding),
              child: IntroControls(onNext: () => _turn(forward: true)),
            ),
          ],
        ),
      ),
    );
    return MultiBlocListener(
      listeners: [
        // A gentle nudge when "Get Started" appears.
        BlocListener<IntroCubit, IntroState>(
          listenWhen: (previous, current) => !previous.isLastPage && current.isLastPage,
          listener: (context, state) => HapticFeedback.mediumImpact(),
        ),
        BlocListener<IntroCubit, IntroState>(
          listenWhen: (previous, current) => !previous.isFinished && current.isFinished,
          listener: (context, state) => AppRouter.pushReplacement(const ComingSoonScreen()),
        ),
      ],
      // Back on a later page goes to the previous page; on the first it leaves.
      child: BlocSelector<IntroCubit, IntroState, bool>(
        selector: (state) => state.page == 0,
        builder: (context, isFirstPage) => PopScope(
          canPop: isFirstPage,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _turn(forward: false);
          },
          child: body,
        ),
      ),
    );
  }
}

/// The stage behind, the swipeable words on top: a swipe anywhere — on
/// Zakio too — turns the page.
class _StagedPages extends StatelessWidget {
  const _StagedPages({required this.pages, required this.position});

  final PageController pages;
  final ValueListenable<double> position;

  /// The stage takes most of the space between the top bar and the
  /// controls — at most a little taller than a scene is at this width (the
  /// room left is the scene's sky) — and always leaves the words room.
  static const double _stageShare = 0.72;
  static const double _stageSky = 1.5;
  static const double _minTextHeight = 150;
  static const double _minStageShare = 0.55;

  static double _stageHeight(BoxConstraints box) {
    final wanted = math.min(box.maxHeight * _stageShare, box.maxWidth * ZakioSceneMetrics.height / ZakioSceneMetrics.width * _stageSky);
    return math.min(wanted, math.max(box.maxHeight - _minTextHeight, box.maxHeight * _minStageShare));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final stageHeight = _stageHeight(box);
        return Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: stageHeight,
              child: ExcludeSemantics(
                child: ZakioStage(scenes: IntroPages.scenes, page: position, alignment: Alignment.bottomCenter),
              ),
            ),
            PageView.builder(
              controller: pages,
              itemCount: IntroPages.count,
              onPageChanged: IntroCubit.get(context).onPageChanged,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(top: stageHeight + 8),
                child: IntroPageText(page: IntroPages.all[index]),
              ),
            ),
          ],
        );
      },
    );
  }
}
