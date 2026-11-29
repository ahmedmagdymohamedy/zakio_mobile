import 'package:zakio/presentation/widgets/zakio_mascot/engine/zakio_curves.dart';

/// What a fully shut eye shows. Only drawn once both lids have met.
enum ZakioClosedEye {
  /// ‿ — a plain closed eye (blink, sleep).
  line,

  /// ^ — the happy squint.
  happy,
}

/// The face channels. "Left" / "right" are the VIEWER's left and right in the
/// front view.
///
/// Mutable on purpose: the controller rewrites one instance every frame
/// instead of allocating a new one.
class ZakioFace {
  /// Gaze inside the eye, each axis −1…1 (+x toward the viewer's right,
  /// +y down). At rest Zakio looks slightly down — right at the child.
  double lookX = 0;
  double lookY = 0.35;
  double eyeScale = 1;
  double pupilScale = 1;

  /// 0 open → 1 shut, both eyes (sleepy, sad, calm).
  double lidTop = 0;

  /// The upper lids' slant: +1 cross (inner corners down), −1 worried
  /// (inner corners up).
  double lidTilt = 0;

  /// Extra closure per eye on top of [lidTop] — blinks and winks.
  double closeLeft = 0;
  double closeRight = 0;
  ZakioClosedEye closedStyle = ZakioClosedEye.line;

  /// 0 → 1 the lower lids push up into a ◠ smiling eye.
  double happyEyes = 0;

  /// 0 → 1 the eyes well up with tears (blue along their bottom).
  double teary = 0;

  /// 0 = no tear; (0, 1] = how far a tear has rolled down the cheek. It
  /// rolls on its own clock — the controller copies it, never blends it.
  double tear = 0;

  /// 0 hidden → 1 brows drawn (Zakio grows brows to emote).
  double brow = 0;

  /// +1 cross (inner ends down), −1 worried (inner ends up).
  double browTilt = 0;

  /// Lifts both brows (surprise, a question).
  double browRaise = 0;

  /// −1 frown … +1 big smile. The brand face rests on a gentle smile.
  double smile = 0.75;

  /// 0 closed → 1 wide open.
  double mouthOpen = 0;
  double mouthWidth = 1;
  double blush = 1;

  void setFrom(ZakioFace o) {
    lookX = o.lookX;
    lookY = o.lookY;
    eyeScale = o.eyeScale;
    pupilScale = o.pupilScale;
    lidTop = o.lidTop;
    lidTilt = o.lidTilt;
    closeLeft = o.closeLeft;
    closeRight = o.closeRight;
    closedStyle = o.closedStyle;
    happyEyes = o.happyEyes;
    teary = o.teary;
    tear = o.tear;
    brow = o.brow;
    browTilt = o.browTilt;
    browRaise = o.browRaise;
    smile = o.smile;
    mouthOpen = o.mouthOpen;
    mouthWidth = o.mouthWidth;
    blush = o.blush;
  }

  /// Moves this face [t] of the way towards [o]. The closed-eye style is
  /// discrete, so it switches once the blend passes the middle.
  void blendTowards(ZakioFace o, double t) {
    const l = ZakioCurves.lerp;
    lookX = l(lookX, o.lookX, t);
    lookY = l(lookY, o.lookY, t);
    eyeScale = l(eyeScale, o.eyeScale, t);
    pupilScale = l(pupilScale, o.pupilScale, t);
    lidTop = l(lidTop, o.lidTop, t);
    lidTilt = l(lidTilt, o.lidTilt, t);
    closeLeft = l(closeLeft, o.closeLeft, t);
    closeRight = l(closeRight, o.closeRight, t);
    if (t >= 0.5) closedStyle = o.closedStyle;
    happyEyes = l(happyEyes, o.happyEyes, t);
    teary = l(teary, o.teary, t);
    brow = l(brow, o.brow, t);
    browTilt = l(browTilt, o.browTilt, t);
    browRaise = l(browRaise, o.browRaise, t);
    smile = l(smile, o.smile, t);
    mouthOpen = l(mouthOpen, o.mouthOpen, t);
    mouthWidth = l(mouthWidth, o.mouthWidth, t);
    blush = l(blush, o.blush, t);
  }

  void reset() => setFrom(_rest);

  static final ZakioFace _rest = ZakioFace();
}

/// One arm, in the body's own 3D frame, so it reads right at any [ZakioPose.turn].
///
/// [raise] lifts it out to the side from hanging (radians; the same number
/// means the same pose on both sides), [swing] tips it forward (+) or back
/// (−) toward where Zakio faces, [bend] curves it like a rubber hose (−1…1)
/// and [reach] stretches it.
class ZakioArmPose {
  double raise = 0;
  double swing = 0;
  double bend = 0;
  double reach = 1;

  void setFrom(ZakioArmPose o) {
    raise = o.raise;
    swing = o.swing;
    bend = o.bend;
    reach = o.reach;
  }

  void blendTowards(ZakioArmPose o, double t) {
    raise = ZakioCurves.lerp(raise, o.raise, t);
    swing = ZakioCurves.lerp(swing, o.swing, t);
    bend = ZakioCurves.lerp(bend, o.bend, t);
    reach = ZakioCurves.lerp(reach, o.reach, t);
  }
}

/// One leg: [swing] tips it forward (+) or back (−) toward where Zakio faces
/// (radians), [spread] opens it out to the side (radians, knees apart) and
/// [lift] raises the foot (design units).
class ZakioLegPose {
  double swing = 0;
  double spread = 0;
  double lift = 0;

  void setFrom(ZakioLegPose o) {
    swing = o.swing;
    spread = o.spread;
    lift = o.lift;
  }

  void blendTowards(ZakioLegPose o, double t) {
    swing = ZakioCurves.lerp(swing, o.swing, t);
    spread = ZakioCurves.lerp(spread, o.spread, t);
    lift = ZakioCurves.lerp(lift, o.lift, t);
  }
}

/// The whole figure at one instant. Distances are design units (the
/// 240 × 300 canvas of `ZakioMetrics`), angles radians.
class ZakioPose {
  /// Seconds since the figure started — drives clock-based touches with no
  /// extra state.
  double clock = 0;

  /// Moves the whole figure (a hop = negative [offsetY]).
  double offsetX = 0;
  double offsetY = 0;

  /// + squashes (wider, shorter), − stretches. Pivots on the feet.
  double squash = 0;

  /// Tilt around the feet in the picture plane (+ leans to the viewer's right).
  double lean = 0;

  /// Turn about the vertical axis: + turns Zakio's face toward the viewer's
  /// right, π/2 is a full profile. This is what lets him walk away from the
  /// camera instead of always facing it.
  double turn = 0;

  /// Extra turn for the head only (the head leads a turn).
  double headTurn = 0;

  /// Head roll about the neck (+ toward the viewer's right) and its bob
  /// along the body (− up) — overlapping action on top of the body.
  double headTilt = 0;
  double headLift = 0;

  /// + perks the antennae up and out (excited), − droops them.
  double antennaPerk = 0;

  /// Each antenna's swing from its springs (radians, + clockwise). Written
  /// by the controller only — moves drive the antennae through the body.
  double antennaLeft = 0;
  double antennaRight = 0;

  final ZakioArmPose armLeft = ZakioArmPose();
  final ZakioArmPose armRight = ZakioArmPose();
  final ZakioLegPose legLeft = ZakioLegPose();
  final ZakioLegPose legRight = ZakioLegPose();
  final ZakioFace face = ZakioFace();

  /// Back to standing still, facing the camera. The face is set separately.
  void resetBody() {
    offsetX = 0;
    offsetY = 0;
    squash = 0;
    lean = 0;
    turn = 0;
    headTurn = 0;
    headTilt = 0;
    headLift = 0;
    antennaPerk = 0;
    antennaLeft = 0;
    antennaRight = 0;
    armLeft.setFrom(_restArm);
    armRight.setFrom(_restArm);
    legLeft.setFrom(_restLeg);
    legRight.setFrom(_restLeg);
  }

  void setFrom(ZakioPose o) {
    clock = o.clock;
    offsetX = o.offsetX;
    offsetY = o.offsetY;
    squash = o.squash;
    lean = o.lean;
    turn = o.turn;
    headTurn = o.headTurn;
    headTilt = o.headTilt;
    headLift = o.headLift;
    antennaPerk = o.antennaPerk;
    antennaLeft = o.antennaLeft;
    antennaRight = o.antennaRight;
    armLeft.setFrom(o.armLeft);
    armRight.setFrom(o.armRight);
    legLeft.setFrom(o.legLeft);
    legRight.setFrom(o.legRight);
    face.setFrom(o.face);
  }

  /// This pose becomes `lerp(from, this, t)` — fades out of an interrupted
  /// move instead of jumping.
  void blendFrom(ZakioPose from, double t) {
    const l = ZakioCurves.lerp;
    offsetX = l(from.offsetX, offsetX, t);
    offsetY = l(from.offsetY, offsetY, t);
    squash = l(from.squash, squash, t);
    lean = l(from.lean, lean, t);
    turn = l(from.turn, turn, t);
    headTurn = l(from.headTurn, headTurn, t);
    headTilt = l(from.headTilt, headTilt, t);
    headLift = l(from.headLift, headLift, t);
    antennaPerk = l(from.antennaPerk, antennaPerk, t);
    _blendArm(armLeft, from.armLeft, t);
    _blendArm(armRight, from.armRight, t);
    _blendLeg(legLeft, from.legLeft, t);
    _blendLeg(legRight, from.legRight, t);
    _scratchFace.setFrom(face);
    face
      ..setFrom(from.face)
      ..blendTowards(_scratchFace, t);
  }

  static void _blendArm(ZakioArmPose arm, ZakioArmPose from, double t) {
    _scratchArm.setFrom(arm);
    arm
      ..setFrom(from)
      ..blendTowards(_scratchArm, t);
  }

  static void _blendLeg(ZakioLegPose leg, ZakioLegPose from, double t) {
    _scratchLeg.setFrom(leg);
    leg
      ..setFrom(from)
      ..blendTowards(_scratchLeg, t);
  }

  static final ZakioArmPose _restArm = ZakioArmPose();
  static final ZakioLegPose _restLeg = ZakioLegPose();
  static final ZakioArmPose _scratchArm = ZakioArmPose();
  static final ZakioLegPose _scratchLeg = ZakioLegPose();
  static final ZakioFace _scratchFace = ZakioFace();
}
