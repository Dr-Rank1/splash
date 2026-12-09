import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared animated liquid fill for bowl-like targets (Medium/High polish).
class LiquidSurface {
  const LiquidSurface._();

  /// Default fill tint ramp for ceramic / water bowls.
  static Color tintForFill(double fill, {Color? base}) {
    final b = base ?? AppColors.waterDeep;
    return Color.lerp(b, AppColors.waterCyan, 0.28 + fill * 0.62)!;
  }

  /// Draws clipped liquid with a sine meniscus, optional micro-bubbles,
  /// and an "almost full" rim glow when [fill] ≥ 0.82.
  static void paintBowlLiquid(
    Canvas canvas, {
    required Rect basin,
    required double fill,
    required double ambientTime,
    required bool reducedMotion,
    required bool polish,
    Color? tint,
    bool showBubbles = true,
  }) {
    if (fill <= 0.01) return;
    final color = tint ?? tintForFill(fill);
    canvas.save();
    canvas.clipPath(Path()..addOval(basin));

    final surfaceY = basin.bottom - basin.height * (0.28 + fill * 0.55);
    final waveAmp = (!polish || reducedMotion) ? 0.0 : (1.4 + fill * 1.2);
    final path = Path();
    final left = basin.left;
    final right = basin.right;
    path.moveTo(left, basin.bottom);
    path.lineTo(left, surfaceY);
    const steps = 10;
    for (var i = 0; i <= steps; i++) {
      final u = i / steps;
      final x = left + (right - left) * u;
      final y = surfaceY +
          math.sin(u * math.pi * 2 + ambientTime * 3.2) * waveAmp +
          math.sin(u * math.pi * 4 - ambientTime * 2.1) * waveAmp * 0.35;
      path.lineTo(x, y);
    }
    path.lineTo(right, basin.bottom);
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.92));

    // Soft highlight band under the surface.
    if (polish) {
      canvas.drawRect(
        Rect.fromLTRB(left + 4, surfaceY - 2, right - 4, surfaceY + 5),
        Paint()..color = Colors.white.withValues(alpha: 0.18),
      );
    }

    if (polish && showBubbles && !reducedMotion && fill > 0.15) {
      for (var i = 0; i < 4; i++) {
        final bx = basin.center.dx + math.sin(ambientTime * 1.7 + i * 1.3) * basin.width * 0.28;
        final by = surfaceY +
            6 +
            ((ambientTime * 18 + i * 21) % math.max(8.0, basin.bottom - surfaceY - 8));
        if (by < basin.bottom - 3) {
          canvas.drawCircle(
            Offset(bx, by),
            1.4 + (i % 2),
            Paint()..color = Colors.white.withValues(alpha: 0.45),
          );
        }
      }
    }
    canvas.restore();

    if (polish && fill >= 0.82) {
      final glow = ((fill - 0.82) / 0.18).clamp(0.0, 1.0);
      canvas.drawOval(
        basin.inflate(3 + glow * 4),
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.18 + glow * 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0 + glow * 2.0,
      );
    }
  }
}
