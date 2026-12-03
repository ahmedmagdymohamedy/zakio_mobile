import 'package:zakio/presentation/widgets/zakio_scenes/scenes/zakio_progress_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/scenes/zakio_puzzle_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/scenes/zakio_steps_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/scenes/zakio_welcome_scene.dart';
import 'package:zakio/presentation/widgets/zakio_scenes/zakio_scene.dart';

export 'scenes/zakio_progress_scene.dart';
export 'scenes/zakio_puzzle_scene.dart';
export 'scenes/zakio_steps_scene.dart';
export 'scenes/zakio_welcome_scene.dart';
export 'zakio_scene.dart';
export 'zakio_stage.dart';

/// Every environment Zakio can stand in, in one place. A new scene is one
/// new file in `scenes/` plus one line here and one in [byName]
/// (`.ai/rules/zakio_mascot.md`, "Environments"). Any screen may use any
/// scene through `ZakioStage`.
abstract final class ZakioScenes {
  /// Hills, clouds, balloons — "welcome!"; he waves, then jumps for joy.
  static const ZakioScene welcome = ZakioWelcomeScene();

  /// Puzzle pieces snap together on his "aha!" — thinking and learning.
  static const ZakioScene puzzle = ZakioPuzzleScene();

  /// He hops up three steps, lighting a star on each — growing, level by level.
  static const ZakioScene steps = ZakioStepsScene();

  /// A parent's progress card fills up; he points at it and cheers.
  static const ZakioScene progress = ZakioProgressScene();

  /// Every scene by a short name — for the review renders and the tests.
  static const Map<String, ZakioScene> byName = {
    'welcome': welcome,
    'puzzle': puzzle,
    'steps': steps,
    'progress': progress,
  };

  static final List<ZakioScene> all = byName.values.toList(growable: false);
}
