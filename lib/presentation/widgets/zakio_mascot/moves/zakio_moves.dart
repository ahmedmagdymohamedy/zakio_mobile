import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_celebrate.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_sad.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_walk.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_wave.dart';

export 'zakio_celebrate.dart';
export 'zakio_sad.dart';
export 'zakio_walk.dart';
export 'zakio_wave.dart';

/// Every animation Zakio knows, in one place. A new animation is one new
/// file in this folder plus one line here (`.ai/rules/zakio_mascot.md`).
abstract final class ZakioMoves {
  /// One-shot: "Hi!" with a wave.
  static const ZakioMove wave = ZakioWave();

  /// One-shot: "Yay!" — a big jump with confetti.
  static const ZakioMove celebrate = ZakioCelebrate();

  /// One-shot: "Oh no…" — sits, a tear and a little rain cloud, then up again.
  static const ZakioMove sad = ZakioSad();

  /// Loops (until `ZakioController.stop`): walking, turned 60° away from
  /// the camera toward the viewer's right / left.
  static const ZakioMove walkRight = ZakioWalk(1);
  static const ZakioMove walkLeft = ZakioWalk(-1);

  /// Every move, for the mascot lab and the tests.
  static const List<ZakioMove> all = [wave, celebrate, sad, walkRight, walkLeft];
}
