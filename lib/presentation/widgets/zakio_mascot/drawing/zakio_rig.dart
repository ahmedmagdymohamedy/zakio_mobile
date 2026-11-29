import 'dart:math' as math;
import 'dart:ui';

import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_lathe.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_limb.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/drawing/zakio_metrics.dart';

/// Zakio's skeleton and fixed shapes: every outline, joint and face mark at
/// rest, in design units. Built once for the app, never per frame.
///
/// Every number is measured from the brand's `full color character.svg`
/// (x → 120 + (x − 251.45) × 0.4, y → 9.2 + 0.4 y), made symmetric — the
/// logo is drawn a few degrees turned, and the rig's [ZakioPose.turn]
/// does that now. The body's silhouette (flipper arms, tall round legs)
/// follows the logo's outline; the face plate (×1.1 wide, ×1.06 tall) and
/// the eyes (×1.26) are drawn bigger than the logo's for cuteness (owner,
/// 2026-11-28).
class ZakioRig {
  ZakioRig._() {
    _buildHead();
    _buildFace();
    _buildTorso();
    _buildBadge();
  }

  static final ZakioRig instance = ZakioRig._();

  static const double cx = ZakioMetrics.centerX;

  // ── head ────────────────────────────────────────────────────────────
  late final Path head;
  late final ZakioLathe headLathe;

  /// The hood turns its head about this point (tilt) — the top of the neck.
  static const Offset neck = Offset(cx, 182);

  /// The face plate's outline as an even ring of points (for turning) and
  /// as a path (front view).
  final List<Offset> facePoints = [];
  late final Path face;

  static const double faceRim = 3.6;

  /// The face sits inside the hood: turned further round than this
  /// (radians), it hides behind the hood's rim.
  static const double faceLimit = 72 * math.pi / 180;

  /// How far the hood's shadow on the top of the face reaches.
  static const double faceShadeDepth = 4;

  // Eyes (.cls-11 socket, .cls-14 iris, .cls-5 pupil, .cls-1 glint), ×1.26.
  static const double eyeSpacing = 33.5;
  static const double eyeY = 117;
  static const double eyeRadius = 21.5;
  static const double irisRadius = 16.7;
  static const double pupilRadius = 8.4;
  static const double glintRadius = 4.4;
  static const Offset glintOffset = Offset(5.6, -5.6);
  static const double smallGlintRadius = 2;
  static const Offset smallGlintOffset = Offset(-5.3, 5.9);

  /// The iris sits a little left of the socket's centre in the logo.
  static const double irisRestX = -0.8;

  static Offset eyeCenter(double side) => Offset(cx + side * eyeSpacing, eyeY);

  // Brows (only drawn to emote), mouth (.cls-3 smile) and cheeks (.cls-9).
  static const double browLift = 6;
  static const double browHalfLength = 10;
  static const Offset mouth = Offset(cx, 143);
  static const double mouthHalfWidth = 10.5;
  static const double mouthStroke = 3.3;
  static const double blushSpacing = 48;
  static const double blushY = 147;
  static const double blushRadiusX = 9;
  static const double blushRadiusY = 5;

  // Antennae (.cls-3 stalks, .cls-2 balls), in the head's 3D frame (x, y
  // relative to the centre line, z toward the camera).
  static const double antennaRootX = 33;
  static const double antennaRootY = 56;
  static const double antennaRootZ = 8;
  static const double antennaBallX = 58.6;
  static const double antennaBallY = 25.5;
  static const double antennaBallZ = -6;
  static const double antennaBallRadius = 13.96;
  static const double stalkRootHalf = 7.2;
  static const double stalkTipHalf = 5.4;

  // ── body ────────────────────────────────────────────────────────────
  late final Path torso;
  late final ZakioLathe torsoLathe;

  /// The chest badge (.cls-4) and its Z (.cls-14), as rings of points.
  static const Offset badgeCenter = Offset(cx, 226.6);
  static const double badgeRadius = 29.4;
  final List<Offset> badgePoints = [];

  /// The badge stops a little short of the body's edge when turned, so it
  /// never reads as a cut in the silhouette.
  static const double badgeLimit = 78 * math.pi / 180;
  final List<Offset> letterPoints = [];

  // Arms, in the body's 3D frame: the logo's flippers — rooted under the
  // head, fat in the middle, ending in a round hand beside the hips.
  static const double shoulderX = 41;
  static const double shoulderY = 188;
  static const double armLength = 53;
  static const double armRootHalf = 13.5;
  static const double armTipHalf = 11.8;
  static const double armRestRaise = 0.45;
  static const double armRestBend = 0.18;

  /// The logo's crease starts below the shoulder: no line round its top.
  static const double creaseTop = shoulderY + 12;

  // Legs: the logo's two tall round lobes, hips high inside the body so a
  // step reads; the round end of each leg is its foot.
  static const double hipX = 27.5;
  static const double hipY = 244;
  static const double legRootHalf = 18;
  static const double legTipHalf = 17;
  static const double legLength = ZakioMetrics.ground - legTipHalf - hipY;

  /// A foot reaches a little forward of its leg — it only shows once Zakio
  /// turns, and tells which way he walks.
  static const double toeReach = 7;

  // ── builders ────────────────────────────────────────────────────────

  void _buildHead() {
    // Right half, top → widest → bottom; the left half mirrors it.
    head = _mirrored(const Offset(cx, 46.09), const [
      [Offset(147.69, 43.65), Offset(171.13, 55.18), Offset(183.36, 65.32)],
      [Offset(198.02, 77.61), Offset(206.82, 95.6), Offset(210, 114.33)],
      [Offset(221.71, 183.47), Offset(147.27, 191.52), Offset(cx, 188.41)],
    ]);
    headLathe = ZakioLathe(head, cx);
  }

  void _buildFace() {
    // From the dip between the two bumps, round the right side to the chin:
    // the logo's face plate, ×1.1 wide and ×1.06 tall about (120, 128).
    face = _mirrored(const Offset(cx, 86.18), const [
      [Offset(130.7, 86.18), Offset(137.38, 77.14), Offset(150.87, 77.14)],
      [Offset(169.42, 77.14), Offset(192.75, 95.53), Offset(192.75, 129.27)],
      [Offset(192.75, 182.88), Offset(121.33, 178.1), Offset(cx, 178.1)],
    ]);
    _sampleRing(face, 56, facePoints);
  }

  void _buildTorso() {
    // The logo's trunk: widest at the hands, narrowing into the legs, with a
    // round arch between them.
    torso = _mirrored(const Offset(cx, 174), const [
      [Offset(138, 174), Offset(157, 176), Offset(161, 188)],
      [Offset(165, 200), Offset(171, 222), Offset(172.5, 240)],
      [Offset(173.5, 254), Offset(170, 266), Offset(162, 273)],
      [Offset(150, 276), Offset(128, 270.5), Offset(cx, 270.5)],
    ]);
    torsoLathe = ZakioLathe(torso, cx);
  }

  void _buildBadge() {
    for (var i = 0; i < 28; i++) {
      final a = 2 * math.pi * i / 28;
      badgePoints.add(badgeCenter + Offset(math.cos(a), math.sin(a)) * badgeRadius);
    }
    // The logo's bold Z, as fractions of the badge radius.
    const z = [
      Offset(-0.44, -0.57),
      Offset(0.46, -0.57),
      Offset(0.46, -0.4),
      Offset(-0.06, 0.31),
      Offset(0.47, 0.31),
      Offset(0.47, 0.55),
      Offset(-0.45, 0.55),
      Offset(-0.45, 0.38),
      Offset(0.08, -0.33),
      Offset(-0.44, -0.33),
    ];
    for (final p in z) {
      letterPoints.add(badgeCenter + p * badgeRadius);
    }
  }

  /// A closed shape symmetric about the centre line: [segments] are the
  /// right half's cubic segments (two controls and an end each) from [top].
  static Path _mirrored(Offset top, List<List<Offset>> segments) {
    Offset mirror(Offset p) => Offset(2 * cx - p.dx, p.dy);
    final path = Path()..moveTo(top.dx, top.dy);
    for (final s in segments) {
      path.cubicTo(s[0].dx, s[0].dy, s[1].dx, s[1].dy, s[2].dx, s[2].dy);
    }
    var start = top;
    final reversed = <List<Offset>>[];
    for (final s in segments) {
      reversed.insert(0, [s[1], s[0], start]);
      start = s[2];
    }
    for (final s in reversed) {
      final a = mirror(s[0]);
      final b = mirror(s[1]);
      final end = mirror(s[2]);
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
    }
    return path..close();
  }

  static void _sampleRing(Path path, int count, List<Offset> out) {
    final metric = path.computeMetrics().first;
    for (var i = 0; i < count; i++) {
      out.add(metric.getTangentForOffset(metric.length * i / count)!.position);
    }
  }

  // ── per-frame solves ───────────────────────────────────────────────

  /// Solves one arm into [out] for this frame. [side] −1 = left. The arm is
  /// placed in 3D (raise out to the side, swing toward where Zakio faces)
  /// and seen through [view].
  void solveArm(double raise, double swing, double bend, double reach, double side, ZakioView view, ZakioLimb out) {
    final r = armRestRaise + raise;
    final cosSwing = math.cos(swing);
    final length = armLength * reach;
    final dx = side * math.sin(r) * cosSwing * length;
    final dy = math.cos(r) * cosSwing * length;
    final dz = math.sin(swing) * length;
    final root = view.turnPoint(side * shoulderX, shoulderY, 0, cx);
    final rootDepth = view.depth;
    final tip = view.turnPoint(side * shoulderX + dx, shoulderY + dy, dz, cx);
    final depth = view.depth;
    view.turnPoint(side * shoulderX + dx * 0.5, shoulderY + dy * 0.5, dz * 0.5, cx);
    out
      ..root = root
      ..tip = tip
      ..rootHalf = armRootHalf
      ..tipHalf = armTipHalf
      ..side = side
      ..depth = (depth + view.depth) / 2
      ..forward = depth - rootDepth;
    _bow(out, armRestBend * (1 - _smooth(raise.abs() / 1.4)) + bend);
  }

  /// Solves one leg into [out]: hip → foot, swung toward where Zakio faces,
  /// opened out to the side by [spread] and lifted.
  void solveLeg(double swing, double spread, double lift, double side, ZakioView view, ZakioLimb out) {
    final cosSwing = math.cos(swing);
    final dx = side * math.sin(spread) * cosSwing * legLength;
    final dy = math.cos(spread) * cosSwing * legLength - lift;
    final dz = math.sin(swing) * legLength;
    final root = view.turnPoint(side * hipX, hipY, 0, cx);
    final rootDepth = view.depth;
    out
      ..root = root
      ..tip = view.turnPoint(side * hipX + dx, hipY + dy, dz, cx)
      ..depth = view.depth
      ..forward = view.depth - rootDepth
      ..rootHalf = legRootHalf
      ..tipHalf = legTipHalf
      ..side = side;
    _bow(out, 0);
  }

  /// The foot under a solved [leg]. Facing the camera it is exactly the
  /// leg's round end (the logo's leg); as Zakio turns it flattens and grows
  /// a toe toward where he faces, its sole staying on the floor. [tilt] tips
  /// the toe up (+) or down. [scratch] holds the outline points (reused
  /// every frame).
  void buildFoot(Path path, ZakioLimb leg, ZakioView view, double tilt, List<Offset> scratch) {
    final turned = view.sin.abs();
    final halfWidth = math.sqrt(_sq(legTipHalf * view.cos) + _sq((legTipHalf + toeReach) * view.sin));
    final halfHeight = legTipHalf * (1 - 0.3 * turned);
    final center = leg.tip + Offset(toeReach * view.sin * 0.6, legTipHalf - halfHeight);
    final c = math.cos(tilt);
    final s = math.sin(tilt);
    for (var i = 0; i < scratch.length; i++) {
      final a = 2 * math.pi * i / scratch.length;
      final x = math.cos(a) * halfWidth;
      final y = math.sin(a) * halfHeight;
      scratch[i] = center + Offset(x * c - y * s, x * s + y * c);
    }
    path.reset();
    ZakioLimb.addSmoothClosed(path, scratch);
  }

  static void _bow(ZakioLimb limb, double bend) {
    final d = limb.tip - limb.root;
    final length = d.distance;
    if (length < 1e-6) {
      limb.control = limb.root;
      return;
    }
    final unit = d / length;
    final outward = Offset(limb.side * unit.dy, -limb.side * unit.dx);
    limb.control = (limb.root + limb.tip) / 2 + outward * (bend * length * 0.5);
  }

  static double _smooth(double x) {
    final t = x < 0 ? 0.0 : (x > 1 ? 1.0 : x);
    return t * t * (3 - 2 * t);
  }

  static double _sq(double v) => v * v;
}
