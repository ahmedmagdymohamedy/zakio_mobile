import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zakio/core/extensions/build_context_ext.dart';
import 'package:zakio/core/resources/string_keys.dart';
import 'package:zakio/presentation/widgets/zakio_wordmark/zakio_wordmark_letters.dart';

/// The ZAKIO wordmark, drawn in code from the logo's own letters in the
/// theme's logo colour (brand purple on light, soft white on dark) — crisp at
/// any size, no image.
///
/// With a [reveal] animation (0 → 1) the letters pop up one after another
/// with a springy overshoot; without one they simply stand.
class ZakioWordmark extends StatelessWidget {
  const ZakioWordmark({super.key, required this.width, this.reveal});

  final double width;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: StringKeys.appName.tr(),
      image: true,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(width, width * ZakioWordmarkLetters.size.height / ZakioWordmarkLetters.size.width),
          painter: _WordmarkPainter(context.appColors.logo, reveal),
        ),
      ),
    );
  }
}

class _WordmarkPainter extends CustomPainter {
  _WordmarkPainter(this.color, this.reveal) : super(repaint: reveal);

  final Color color;
  final Animation<double>? reveal;

  /// Each letter's share of the reveal, and how far apart they start.
  static const double _letterSpan = 0.44;
  static const double _stagger = 0.14;

  /// How far a letter rises from as it pops in (logo units).
  static const double _rise = 46;

  static final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / ZakioWordmarkLetters.size.width;
    final progress = reveal?.value ?? 1;
    canvas.save();
    canvas.scale(scale);
    for (var i = 0; i < ZakioWordmarkLetters.all.length; i++) {
      final q = ((progress - i * _stagger) / _letterSpan).clamp(0.0, 1.0);
      if (q <= 0) continue;
      final pop = Curves.easeOutBack.transform(q);
      final box = ZakioWordmarkLetters.bounds[i];
      final pivot = box.bottomCenter;
      _paint.color = color.withValues(alpha: color.a * Curves.easeOut.transform((q * 2.5).clamp(0.0, 1.0)));
      canvas.save();
      canvas.translate(pivot.dx, pivot.dy + _rise * (1 - Curves.easeOutCubic.transform(q)));
      canvas.scale(0.4 + 0.6 * pop);
      canvas.translate(-pivot.dx, -pivot.dy);
      canvas.drawPath(ZakioWordmarkLetters.all[i], _paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WordmarkPainter old) => old.color != color || old.reveal != reveal;
}
