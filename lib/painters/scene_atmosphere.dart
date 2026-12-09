import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Medium/High-only atmospheric overlays: parallax drift, ambient critters,
/// soft light rays, vignette, and contact shadows. Kept allocation-light.
class SceneAtmosphere {
  const SceneAtmosphere._();

  /// Extra world-space margin so ultra-wide letterbox sides stay filled.
  static const double ultraWidePad = 180.0;

  static double paddedMinX(double minX) => minX - ultraWidePad;
  static double paddedMaxX(double maxX) => maxX + ultraWidePad;

  /// Far / mid parallax silhouettes that drift slowly (no saveLayer).
  static void paintParallaxLayers(
    Canvas canvas, {
    required LevelScene scene,
    required double minX,
    required double maxX,
    required double ambientTime,
    required bool reducedMotion,
    required Color farTint,
    required Color midTint,
  }) {
    final t = reducedMotion ? 0.0 : ambientTime;
    final farShift = math.sin(t * 0.12) * 10.0;
    final midShift = math.sin(t * 0.22 + 0.8) * 16.0;
    final lo = paddedMinX(minX);
    final hi = paddedMaxX(maxX);

    // Far hills / cloud band.
    final farPaint = Paint()..color = farTint.withValues(alpha: 0.28);
    for (var i = 0; i < 5; i++) {
      final cx = lo + ((i + 0.5) / 5.0) * (hi - lo) + farShift * (1.0 + i * 0.15);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, 118.0 + (i % 2) * 12.0),
          width: 220 + i * 28.0,
          height: 54 + (i % 3) * 8.0,
        ),
        farPaint,
      );
    }

    // Mid tree / structure blobs.
    final midPaint = Paint()..color = midTint.withValues(alpha: 0.22);
    for (var i = 0; i < 6; i++) {
      final cx = lo + ((i + 0.2) / 6.0) * (hi - lo) + midShift;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, WorldMetrics.floorY - 70 - (i % 2) * 18.0),
            width: 48 + (i % 3) * 14.0,
            height: 90 + (i % 2) * 24.0,
          ),
          const Radius.circular(10),
        ),
        midPaint,
      );
    }

    // Scene-flavored accents on the near parallax strip.
    switch (scene) {
      case LevelScene.pier ||
            LevelScene.poolParty ||
            LevelScene.aquarium ||
            LevelScene.submarine:
        _paintWaveHints(canvas, lo, hi, t, reducedMotion);
      case LevelScene.moon || LevelScene.alley || LevelScene.campfire:
        _paintStarHints(canvas, lo, hi, t, reducedMotion);
      default:
        break;
    }
  }

  static void _paintWaveHints(
    Canvas canvas,
    double lo,
    double hi,
    double t,
    bool reducedMotion,
  ) {
    final paint = Paint()
      ..color = AppColors.azure.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (var row = 0; row < 3; row++) {
      final y = WorldMetrics.floorY - 28.0 - row * 16.0;
      final path = Path();
      var started = false;
      for (var x = lo; x <= hi; x += 28) {
        final yy = y +
            (reducedMotion
                ? 0.0
                : math.sin(x * 0.04 + t * 1.6 + row) * 3.5);
        if (!started) {
          path.moveTo(x, yy);
          started = true;
        } else {
          path.lineTo(x, yy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  static void _paintStarHints(
    Canvas canvas,
    double lo,
    double hi,
    double t,
    bool reducedMotion,
  ) {
    for (var i = 0; i < 14; i++) {
      final x = lo + (i * 97.0) % (hi - lo);
      final y = 40.0 + (i * 37) % 120;
      final twinkle = reducedMotion
          ? 0.55
          : 0.35 + 0.45 * (0.5 + 0.5 * math.sin(t * 2.4 + i));
      canvas.drawCircle(
        Offset(x, y),
        1.6 + (i % 3) * 0.4,
        Paint()..color = Colors.white.withValues(alpha: twinkle * 0.7),
      );
    }
  }

  /// Birds, fireflies, bubbles, steam, snow, embers — capped loops.
  static void paintAmbientCritters(
    Canvas canvas, {
    required LevelScene scene,
    required double minX,
    required double maxX,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    if (reducedMotion) return;
    final lo = paddedMinX(minX);
    final hi = paddedMaxX(maxX);
    final span = math.max(1.0, hi - lo);
    final t = ambientTime;

    switch (scene) {
      case LevelScene.park ||
            LevelScene.forestPond ||
            LevelScene.golfCourse ||
            LevelScene.treehouse ||
            LevelScene.festival:
        for (var i = 0; i < 3; i++) {
          final x = lo + ((t * 28 + i * 210) % span);
          final y = 70.0 + i * 22 + math.sin(t * 2.2 + i) * 8;
          _bird(canvas, Offset(x, y), t + i);
        }
      case LevelScene.moon || LevelScene.alley:
        for (var i = 0; i < 10; i++) {
          final x = lo + ((i * 73.0 + math.sin(t * 0.7 + i) * 12) % span);
          final y = 90.0 + (i * 29) % 160 + math.sin(t * 3 + i) * 6;
          final a = 0.25 + 0.45 * (0.5 + 0.5 * math.sin(t * 5 + i));
          canvas.drawCircle(
            Offset(x, y),
            2.0,
            Paint()..color = const Color(0xFFFDE047).withValues(alpha: a),
          );
        }
      case LevelScene.aquarium || LevelScene.submarine || LevelScene.poolParty:
        for (var i = 0; i < 12; i++) {
          final x = lo + ((i * 61.0) % span);
          final rise = (t * 22 + i * 40) % 200;
          final y = WorldMetrics.floorY - 40 - rise;
          canvas.drawCircle(
            Offset(x + math.sin(t + i) * 6, y),
            2.2 + (i % 3) * 0.6,
            Paint()..color = Colors.white.withValues(alpha: 0.35),
          );
        }
      case LevelScene.snow:
        for (var i = 0; i < 16; i++) {
          final x = lo + ((i * 53.0 + t * 18) % span);
          final y = ((t * 40 + i * 37) % (WorldMetrics.floorY - 40));
          canvas.drawCircle(
            Offset(x, y),
            2.0,
            Paint()..color = Colors.white.withValues(alpha: 0.72),
          );
        }
      case LevelScene.volcano || LevelScene.campfire:
        if (scene == LevelScene.campfire) {
          for (var i = 0; i < 8; i++) {
            final x = lo + ((i * 73.0 + math.sin(t * 0.7 + i) * 12) % span);
            final y = 90.0 + (i * 29) % 160 + math.sin(t * 3 + i) * 6;
            final a = 0.25 + 0.45 * (0.5 + 0.5 * math.sin(t * 5 + i));
            canvas.drawCircle(
              Offset(x, y),
              2.0,
              Paint()..color = const Color(0xFFFDE047).withValues(alpha: a),
            );
          }
        }
        for (var i = 0; i < 8; i++) {
          final x = 200.0 + i * 70 + math.sin(t + i) * 8;
          final rise = (t * 48 + i * 33) % 180;
          canvas.drawCircle(
            Offset(x, WorldMetrics.floorY - 50 - rise),
            2.4,
            Paint()
              ..color = const Color(0xFFF97316)
                  .withValues(alpha: (1 - rise / 180) * 0.7),
          );
        }
      case LevelScene.bathroom || LevelScene.kitchen || LevelScene.restroom:
        for (var i = 0; i < 6; i++) {
          final x = 520.0 + i * 40;
          final rise = (t * 18 + i * 28) % 120;
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, WorldMetrics.floorY - 80 - rise),
              width: 18,
              height: 10,
            ),
            Paint()..color = Colors.white.withValues(alpha: 0.18),
          );
        }
      case LevelScene.roadside || LevelScene.desert:
        for (var i = 0; i < 4; i++) {
          final x = lo + ((t * 55 + i * 160) % span);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, 160.0 + i * 8),
              width: 36,
              height: 10,
            ),
            Paint()..color = Colors.white.withValues(alpha: 0.22),
          );
        }
      default:
        // Soft drifting clouds for remaining daylight scenes.
        for (var i = 0; i < 3; i++) {
          final x = lo + ((t * 12 + i * 260) % span);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, 64.0 + i * 18),
              width: 90,
              height: 28,
            ),
            Paint()..color = Colors.white.withValues(alpha: 0.28),
          );
        }
    }
  }

  static void _bird(Canvas canvas, Offset p, double t) {
    final wing = math.sin(t * 10) * 5;
    final paint = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.45)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p, p + Offset(-7, -3 - wing), paint);
    canvas.drawLine(p, p + Offset(7, -3 - wing), paint);
  }

  /// Soft god-rays from upper-left (or moon glow at night).
  static void paintLightRays(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double ambientTime,
    required bool reducedMotion,
    required bool night,
  }) {
    final origin = night
        ? Offset((minX + maxX) * 0.55, 36)
        : Offset(minX + 80, -20);
    final pulse = reducedMotion
        ? 0.12
        : 0.10 + 0.04 * math.sin(ambientTime * 0.8);
    final paint = Paint()
      ..color = (night ? const Color(0xFFC7D2FE) : const Color(0xFFFFF7ED))
          .withValues(alpha: pulse);
    for (var i = 0; i < 5; i++) {
      final a0 = (night ? 0.6 : 0.35) + i * 0.14;
      final a1 = a0 + 0.06;
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(
          origin.dx + math.cos(a0) * 620,
          origin.dy + math.sin(a0) * 520,
        )
        ..lineTo(
          origin.dx + math.cos(a1) * 620,
          origin.dy + math.sin(a1) * 520,
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  /// Edge vignette in screen space (cheap radial-ish gradients via rects).
  static void paintVignette(Canvas canvas, Size size) {
    final top = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.22));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.22), top);

    final bottom = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Colors.black.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
      );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
      bottom,
    );

    final side = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.black.withValues(alpha: 0.12),
          Colors.transparent,
          Colors.transparent,
          Colors.black.withValues(alpha: 0.12),
        ],
        stops: const [0.0, 0.12, 0.88, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, side);
  }

  static void paintContactShadow(
    Canvas canvas, {
    required Offset center,
    required double width,
    double height = 14,
    double alpha = 0.16,
  }) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: width, height: height),
      Paint()..color = Colors.black.withValues(alpha: alpha),
    );
  }
}
