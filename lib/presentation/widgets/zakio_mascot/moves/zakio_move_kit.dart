import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_move.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';

/// Small helpers shared by moves, so each idea is written once.
abstract final class ZakioMoveKit {
  /// A turn smaller than this counts as facing the child — well under what
  /// [faceTheChild] leaves of a walk's turn, so the chosen arm never flips.
  static const double _facingTurn = 0.02;

  /// +1 when Zakio faces the viewer's right (or the child), −1 the left:
  /// the side whose arm a one-shot uses, so it shows beside his big head.
  static double facingSide(double turn) => turn < -_facingTurn ? -1 : 1;

  /// Turns Zakio almost all the way back to the child by [weight] (0…1) —
  /// how a one-shot played while walking says its thing to the child.
  static void faceTheChild(ZakioMoveFrame f, double weight) => f.body.turn -= f.body.turn * 0.92 * weight;

  /// Holds still what a loop is doing underneath by [weight] (0…1) — the
  /// walk's steps, arm swing and bob — for a one-shot that needs the whole
  /// body (a jump, sitting down). Call it before adding the one-shot's motion.
  static void pauseLoop(ZakioMoveFrame f, double weight) {
    final keep = 1 - weight;
    final b = f.body
      ..offsetY *= keep
      ..lean *= keep
      ..headLift *= keep;
    _pauseLeg(b.legLeft, keep);
    _pauseLeg(b.legRight, keep);
    b.armLeft.swing *= keep;
    b.armRight.swing *= keep;
  }

  static void _pauseLeg(ZakioLegPose leg, double keep) {
    leg
      ..swing *= keep
      ..spread *= keep
      ..lift *= keep;
  }
}
