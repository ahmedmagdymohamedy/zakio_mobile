import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_celebrate.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_hop.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_land.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_point.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_sad.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_think.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_walk.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/moves/zakio_wave.dart';

export 'zakio_celebrate.dart';
export 'zakio_hop.dart';
export 'zakio_land.dart';
export 'zakio_point.dart';
export 'zakio_sad.dart';
export 'zakio_think.dart';
export 'zakio_walk.dart';
export 'zakio_wave.dart';

/// Every animation Zakio knows, in one place. A new animation is one new
/// file in this folder plus one line here and one in [byName]
/// (`.ai/rules/zakio_mascot.md`).
abstract final class ZakioMoves {
  /// One-shot: "Hi!" with a wave.
  static const ZakioMove wave = ZakioWave();

  /// One-shot: "Yay!" — a big jump with confetti.
  static const ZakioMove celebrate = ZakioCelebrate();

  /// One-shot: "Oh no…" — sits, a tear and a little rain cloud, then up again.
  static const ZakioMove sad = ZakioSad();

  /// One-shot: "Ta-da!" — drops in from above and lands (the screen moves
  /// him down over `ZakioLand.fallSeconds`).
  static const ZakioMove land = ZakioLand();

  /// One-shot: "Hmm… aha!" — scratches his head, then gets the idea.
  static const ZakioMove think = ZakioThink();

  /// One-shots: one bouncy hop toward the viewer's right / left (the
  /// screen moves him to where he lands).
  static const ZakioMove hopRight = ZakioHop(1);
  static const ZakioMove hopLeft = ZakioHop(-1);

  /// One-shots: "Look at this!" — points toward the viewer's right / left.
  static const ZakioMove pointRight = ZakioPoint(1);
  static const ZakioMove pointLeft = ZakioPoint(-1);

  /// Loops (until `ZakioController.stop`): walking, turned 60° away from
  /// the camera toward the viewer's right / left.
  static const ZakioMove walkRight = ZakioWalk(1);
  static const ZakioMove walkLeft = ZakioWalk(-1);

  /// Every move by a short name — for the mascot lab, the review renders and
  /// the tests.
  static const Map<String, ZakioMove> byName = {
    'wave': wave,
    'celebrate': celebrate,
    'sad': sad,
    'land': land,
    'think': think,
    'hopRight': hopRight,
    'hopLeft': hopLeft,
    'pointRight': pointRight,
    'pointLeft': pointLeft,
    'walkRight': walkRight,
    'walkLeft': walkLeft,
  };

  /// Every move.
  static final List<ZakioMove> all = byName.values.toList(growable: false);
}
