import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zakio/presentation/widgets/zakio_mascot/zakio_mascot.dart';
import 'package:zakio/presentation/widgets/zakio_wordmark/zakio_wordmark.dart';

/// The splash's logo, alive: Zakio drops in from above and lands with a
/// "ta-da" (`ZakioLand`), then the ZAKIO letters pop up one by one beneath
/// him. With reduced motion both simply stand there.
class SplashLogo extends StatefulWidget {
  const SplashLogo({super.key});

  @override
  State<SplashLogo> createState() => _SplashLogoState();
}

class _SplashLogoState extends State<SplashLogo> with SingleTickerProviderStateMixin {
  /// The whole entrance; it fits well inside the splash's minimum time.
  static const Duration _entrance = Duration(milliseconds: 1500);

  /// When the letters start, as a share of the entrance — just after he lands.
  static const double _lettersFrom = 0.36;

  late final AnimationController _entranceController = AnimationController(vsync: this, duration: _entrance);
  late final Animation<double> _letters = CurvedAnimation(parent: _entranceController, curve: const Interval(_lettersFrom, 1));
  final ZakioController _zakio = ZakioController();
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _entranceController.value = 1;
      return;
    }
    _entranceController.forward();
    _zakio.play(ZakioMoves.land);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _zakio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mascotSize = math.min(width * 0.42, 190.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Drop(
          entrance: _entranceController,
          height: mascotSize * 2,
          child: ZakioMascot(controller: _zakio, size: mascotSize),
        ),
        SizedBox(height: mascotSize * 0.12),
        ZakioWordmark(width: mascotSize * 1.2, reveal: _letters),
      ],
    );
  }
}

/// Drops [child] from [height] above its place, accelerating like a fall,
/// landing exactly when `ZakioLand` touches down; it fades in on the way.
class _Drop extends StatelessWidget {
  const _Drop({required this.entrance, required this.height, required this.child});

  final AnimationController entrance;
  final double height;
  final Widget child;

  static final double _fallShare = ZakioLand.fallSeconds * 1000 / _SplashLogoState._entrance.inMilliseconds;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: entrance,
      builder: (context, child) {
        final fall = (entrance.value / _fallShare).clamp(0.0, 1.0);
        return Opacity(
          opacity: (fall * 4).clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, -height * (1 - fall * fall)), child: child),
        );
      },
      child: child,
    );
  }
}
