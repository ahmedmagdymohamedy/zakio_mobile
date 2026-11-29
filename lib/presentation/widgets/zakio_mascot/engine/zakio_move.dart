import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_pose.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/fx/zakio_fx.dart';

/// One animation Zakio can perform — the unit every new animation is built
/// from (`.ai/rules/zakio_mascot.md`). One move per file under `moves/`,
/// listed once in `ZakioMoves`.
///
/// A move is a pure function of time: [apply] adds its motion to the pose
/// for one frame, and [paintBehind] / [paintFront] draw its props and
/// particles from the same clock. It stores nothing, so a move is a `const`
/// value and a frame can be replayed exactly.
///
/// Two kinds:
/// - a **one-shot** ([seconds] is set) — every curve is 0 at both ends, so it
///   starts and ends exactly at rest and chains with anything;
/// - a **loop** ([seconds] is null) — it runs until `ZakioController.stop`,
///   and scales everything it adds by `ZakioMoveFrame.weight`, which the
///   controller ramps 0 → 1 over [blendSeconds] when it starts and back to 0
///   when it stops.
///
/// A loop and a one-shot can play together (wave while walking): channels
/// add up, and the one-shot's face wins.
abstract class ZakioMove {
  const ZakioMove();

  /// Length of a one-shot; null for a loop.
  double? get seconds;

  bool get loops => seconds == null;

  /// How long a loop takes to blend in and out.
  double get blendSeconds => 0.3;

  /// Seconds the move's effects keep drawing after it ends (a last puff of
  /// dust settling). [apply] is not called during the tail.
  double get fxTail => 0;

  void apply(ZakioMoveFrame f);

  /// Drawn behind the figure (dust, a glow on the floor).
  void paintBehind(ZakioFxFrame fx) {}

  /// Drawn in front of the figure (sparkles, confetti, motion marks).
  void paintFront(ZakioFxFrame fx) {}
}

/// What a move writes for one frame. The controller fills [body] with the
/// idle pose and [face] with the current face; the move adds its motion to
/// [body], writes the face it wants into [face], how strongly into
/// [faceWeight], and asks for jelly impulses through [jiggle].
class ZakioMoveFrame {
  late ZakioPose body;
  final ZakioFace face = ZakioFace();
  double faceWeight = 0;

  /// Seconds since the move started, and at the previous frame.
  double t = 0;
  double previousT = 0;

  /// One-shots: progress 0…1. Loops: 0.
  double p = 0;

  /// Loops: 0…1 blend in / out. One-shots: 1.
  double weight = 1;

  /// A squash impulse collected this frame (a landing).
  double jiggle = 0;

  /// True on the one frame the move passes [seconds].
  bool crossed(double seconds) => previousT < seconds && t >= seconds;
}

/// A move being performed: its clock and blend. The renderer reads these to
/// draw the move's effects; only the controller writes them.
class ZakioMoveRun {
  ZakioMoveRun(this.move);

  final ZakioMove move;
  double t = 0;
  double weight = 0;

  /// A loop asked to stop: its weight is falling to 0.
  bool stopping = false;

  /// Seconds of effects left after the move ended (see [ZakioMove.fxTail]).
  double tailLeft = 0;
}
