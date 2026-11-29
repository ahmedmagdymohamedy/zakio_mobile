/// Sizes, corners and spacing shared by every screen — the design tokens of
/// `.ai/rules/design_guidelines.md`. A widget never types these numbers.
abstract class AppDimens {
  /// Buttons, cards, inputs, tiles.
  static const double radius = 16;

  /// Dialogs and bottom sheets.
  static const double sheetRadius = 28;

  /// How far a clickable face stands above its lip; a press sinks it to 0.
  static const double pressDepth = 5;

  /// Outlines (secondary buttons, inputs).
  static const double borderWidth = 2;

  /// The main button of a parent screen.
  static const double buttonHeight = 56;

  /// Smallest tappable size on a parent screen.
  static const double parentTouchTarget = 48;

  /// Smallest tappable size on a child screen (after the child gate):
  /// small fingers, no precision.
  static const double childTouchTarget = 64;

  /// Space between a screen's edge and its content.
  static const double screenPadding = 16;
}
