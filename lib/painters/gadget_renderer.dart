import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../theme/app_theme.dart';

/// Canvas art for Chapter 7–8 gadgets (bounce pads, prisms, tunnels, …).
class GadgetRenderer {
  const GadgetRenderer._();

  static void paintAll(
    Canvas canvas, {
    required PhysicsEngine engine,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    _paintWindTunnels(canvas, engine, ambientTime, reducedMotion);
    _paintGravityFlipStrips(canvas, engine, ambientTime, reducedMotion);
    _paintSlowMoZones(canvas, engine, ambientTime, reducedMotion);
    _paintBouncePads(canvas, engine, reducedMotion);
    _paintSplitterPrisms(canvas, engine, ambientTime, reducedMotion);
    _paintPressureSwitches(canvas, engine);
    _paintRotatingPaddles(canvas, engine);
  }

  static void _paintBouncePads(
    Canvas canvas,
    PhysicsEngine engine,
    bool reducedMotion,
  ) {
    for (var i = 0; i < engine.level.bouncePads.length; i++) {
      final pad = engine.level.bouncePads[i];
      final pulse = reducedMotion ? 0.0 : (engine.bouncePadPulses[i] ?? 0.0);
      final r = pad.radius * (1.0 - pulse * 0.22);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(AppColors.mint, Colors.white, pulse)!,
            AppColors.azureLip,
          ],
        ).createShader(Rect.fromCircle(center: pad.center, radius: r));
      canvas.drawCircle(pad.center, r, paint);
      canvas.drawCircle(
        pad.center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white.withValues(alpha: 0.7),
      );
    }
  }

  static void _paintSplitterPrisms(
    Canvas canvas,
    PhysicsEngine engine,
    double t,
    bool reducedMotion,
  ) {
    for (final prism in engine.level.splitterPrisms) {
      final path = Path();
      for (var i = 0; i < 3; i++) {
        final a = -math.pi / 2 + i * 2 * math.pi / 3 + (reducedMotion ? 0 : t * 0.4);
        final x = prism.center.dx + math.cos(a) * prism.radius;
        final y = prism.center.dy + math.sin(a) * prism.radius;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFE0F2FE),
              AppColors.azure,
              const Color(0xFFFCE7F3),
            ],
          ).createShader(Rect.fromCircle(
            center: prism.center,
            radius: prism.radius,
          )),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
    }
  }

  static void _paintSlowMoZones(
    Canvas canvas,
    PhysicsEngine engine,
    double t,
    bool reducedMotion,
  ) {
    for (final zone in engine.level.slowMoZones) {
      final shimmer = reducedMotion ? 0.35 : 0.25 + 0.15 * math.sin(t * 3);
      canvas.drawCircle(
        zone.center,
        zone.radius,
        Paint()
          ..color = const Color(0xFFA5F3FC).withValues(alpha: shimmer)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        zone.center,
        zone.radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.azure.withValues(alpha: 0.7),
      );
      for (var i = 0; i < 6; i++) {
        final a = t * 1.2 + i * math.pi / 3;
        final p = Offset(
          zone.center.dx + math.cos(a) * zone.radius * 0.55,
          zone.center.dy + math.sin(a) * zone.radius * 0.55,
        );
        canvas.drawCircle(
          p,
          3,
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
      }
    }
  }

  static void _paintPressureSwitches(Canvas canvas, PhysicsEngine engine) {
    for (var i = 0; i < engine.level.pressureSwitches.length; i++) {
      final sw = engine.level.pressureSwitches[i];
      final open =
          i < engine.pressureSwitchOpen.length && engine.pressureSwitchOpen[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(sw.switchRect, const Radius.circular(6)),
        Paint()
          ..color = open
              ? AppColors.mint.withValues(alpha: 0.55)
              : AppColors.gold.withValues(alpha: 0.45),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(sw.switchRect, const Radius.circular(6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = open ? AppColors.mint : AppColors.goldLip,
      );
      final gate = sw.gate;
      if (gate != null && !open) {
        canvas.drawLine(
          gate.start,
          gate.end,
          Paint()
            ..color = const Color(0xFF64748B)
            ..strokeWidth = 8
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  static void _paintRotatingPaddles(Canvas canvas, PhysicsEngine engine) {
    for (final pad in engine.activeRotatingPaddles) {
      canvas.drawLine(
        pad.$1,
        pad.$2,
        Paint()
          ..color = const Color(0xFFFB923C)
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(pad.$1, 8, Paint()..color = const Color(0xFFEA580C));
    }
  }

  static void _paintGravityFlipStrips(
    Canvas canvas,
    PhysicsEngine engine,
    double t,
    bool reducedMotion,
  ) {
    for (final strip in engine.level.gravityFlipStrips) {
      canvas.drawRect(
        strip.rect,
        Paint()..color = const Color(0xFFC084FC).withValues(alpha: 0.22),
      );
      canvas.drawRect(
        strip.rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFFA855F7),
      );
      final midX = strip.rect.center.dx;
      final phase = reducedMotion ? 0.0 : math.sin(t * 4);
      final y0 = strip.rect.center.dy - 16 * phase;
      final path = Path()
        ..moveTo(midX - 10, y0 + 12)
        ..lineTo(midX, y0 - 12)
        ..lineTo(midX + 10, y0 + 12);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white.withValues(alpha: 0.8),
      );
    }
  }

  static void _paintWindTunnels(
    Canvas canvas,
    PhysicsEngine engine,
    double t,
    bool reducedMotion,
  ) {
    for (final tunnel in engine.level.windTunnels) {
      canvas.drawRect(
        tunnel.rect,
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.18),
      );
      canvas.drawRect(
        tunnel.rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.azureLip.withValues(alpha: 0.7),
      );
      final dir = tunnel.forceX >= 0 ? 1.0 : -1.0;
      for (var i = 0; i < 4; i++) {
        final drift = reducedMotion ? i * 18.0 : ((t * 80 + i * 22) % tunnel.rect.width);
        final x = tunnel.forceX >= 0
            ? tunnel.rect.left + drift
            : tunnel.rect.right - drift;
        final y = tunnel.rect.center.dy + (i - 1.5) * 10;
        canvas.drawLine(
          Offset(x, y),
          Offset(x + dir * 18, y),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.55)
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }
}
