import 'dart:ui';

/// The design canvas Zakio is drawn on. The widget scales it to its size, so
/// every number in the mascot code is in these units. Measured from the
/// brand's `full color character.svg` at 0.4 units per SVG unit.
abstract final class ZakioMetrics {
  static const double width = 240;
  static const double height = 300;
  static const double centerX = 120;

  /// Height ÷ width of the canvas: a figure `size` wide is this many times as tall.
  static const double aspect = height / width;

  /// Where the feet touch the floor. Squash and lean pivot here, so Zakio
  /// stays planted.
  static const double ground = 292;
  static const Offset groundPoint = Offset(centerX, ground);
}
