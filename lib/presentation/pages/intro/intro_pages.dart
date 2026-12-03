import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scenes.dart';

/// One introduction page: the scene Zakio plays in, and its words.
class IntroPage {
  const IntroPage({required this.scene, required this.titleKey, required this.subtitleKey});

  final ZakioScene scene;
  final String titleKey;
  final String subtitleKey;
}

/// The introduction's pages, in order (1_introduction, US-02 … US-05).
abstract final class IntroPages {
  static const List<IntroPage> all = [
    IntroPage(scene: ZakioScenes.welcome, titleKey: StringKeys.introWelcomeTitle, subtitleKey: StringKeys.introWelcomeSubtitle),
    IntroPage(scene: ZakioScenes.puzzle, titleKey: StringKeys.introMindTitle, subtitleKey: StringKeys.introMindSubtitle),
    IntroPage(scene: ZakioScenes.steps, titleKey: StringKeys.introAdaptiveTitle, subtitleKey: StringKeys.introAdaptiveSubtitle),
    IntroPage(scene: ZakioScenes.progress, titleKey: StringKeys.introProgressTitle, subtitleKey: StringKeys.introProgressSubtitle),
  ];

  static int get count => all.length;

  static final List<ZakioScene> scenes = [for (final page in all) page.scene];
}
