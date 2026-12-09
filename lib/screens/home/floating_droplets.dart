import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/tokens/splash_tokens.dart';

/// Soft decorative droplets drifting behind the home UI (skipped under reduced motion).
class FloatingDroplets extends StatelessWidget {
  const FloatingDroplets({
    super.key,
    required this.time,
    required this.enabled,
  });

  final double time;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    final t = context.tokens;
    return IgnorePointer(
      child: CustomPaint(
        painter: _DropletPainter(time: time, azure: t.azure, aqua: t.aqua),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DropletPainter extends CustomPainter {
  _DropletPainter({
    required this.time,
    required this.azure,
    required this.aqua,
  });

  final double time;
  final Color azure;
  final Color aqua;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < 14; i++) {
      final seedX = rnd.nextDouble();
      final seedY = rnd.nextDouble();
      final speed = 0.15 + rnd.nextDouble() * 0.25;
      final r = 2.5 + rnd.nextDouble() * 4.5;
      final x = (seedX + math.sin(time * speed + i) * 0.04) * size.width;
      final y = ((seedY + time * speed * 0.04) % 1.2) * size.height - 40;
      final paint = Paint()
        ..color = (i.isEven ? azure : aqua).withValues(alpha: 0.18);
      canvas.drawCircle(Offset(x, y), r, paint);
      canvas.drawCircle(
        Offset(x - r * 0.25, y - r * 0.3),
        r * 0.35,
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DropletPainter oldDelegate) =>
      oldDelegate.time != time;
}
