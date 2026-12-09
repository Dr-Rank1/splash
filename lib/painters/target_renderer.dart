import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'liquid_surface.dart';

/// Draws each distinct TargetKind (bush, pond, campfire, bottle, boat, urinal,
/// crater, golden throne, etc.) with bullseye rings & fill feedback.
class TargetRenderer {
  const TargetRenderer._();

  static void paintTarget(
    Canvas canvas, {
    required PhysicsEngine engine,
    required RoomThemePalette palette,
    required double ambientTime,
    required bool reducedMotion,
    bool polish = true,
    String tapToLiftLabel = 'TAP TO LIFT!',
  }) {
    final tx = engine.currentToiletX;
    final rimY = engine.currentBowlRimY;
    final hw = engine.level.bowlHalfWidth;

    // Hit squash: briefly widen + shorten on pulse.
    final pulse = reducedMotion ? 0.0 : engine.targetHitPulse;
    final sx = 1.0 + pulse * (polish ? 0.07 : 0.045);
    final sy = 1.0 - pulse * (polish ? 0.05 : 0.02);
    canvas.save();
    if (pulse > 0.01) {
      canvas.translate(tx, rimY);
      canvas.scale(sx, sy);
      canvas.translate(-tx, -rimY);
    }

    switch (engine.level.targetKind) {
      case TargetKind.toilet:
      case TargetKind.goldenThrone:
        _paintCeramicToilet(
          canvas,
          engine: engine,
          palette: palette,
          tx: tx,
          rimY: rimY,
          hw: hw,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
          polish: polish,
          isRoyalGold: engine.level.targetKind == TargetKind.goldenThrone,
          tapToLiftLabel: tapToLiftLabel,
        );
      case TargetKind.bush:
        _paintBush(canvas, engine, tx, rimY, hw, ambientTime);
      case TargetKind.pond:
        _paintPond(canvas, engine, tx, rimY, hw, ambientTime);
      case TargetKind.campfire:
        _paintCampfire(canvas, engine, tx, rimY, hw, ambientTime, reducedMotion);
      case TargetKind.bottle:
        _paintBottle(canvas, engine, tx, rimY, hw);
      case TargetKind.rowboat:
        _paintRowboat(canvas, engine, tx, rimY, hw);
      case TargetKind.bucket:
        _paintBucket(canvas, engine, tx, rimY, hw);
      case TargetKind.urinal:
        _paintUrinal(canvas, engine, tx, rimY, hw);
      case TargetKind.oasis:
        _paintOasis(canvas, engine, tx, rimY, hw);
      case TargetKind.fountain:
        _paintFountain(canvas, engine, tx, rimY, hw);
      case TargetKind.snowPile:
        _paintSnowPile(canvas, engine, tx, rimY, hw);
      case TargetKind.sink:
        _paintSink(canvas, engine, tx, rimY, hw);
      case TargetKind.trough:
        _paintTrough(canvas, engine, tx, rimY, hw);
      case TargetKind.crater:
        _paintCrater(canvas, engine, tx, rimY, hw);
      case TargetKind.drain:
        _paintDrain(canvas, engine, tx, rimY, hw);
      case TargetKind.hotSpring:
        _paintHotSpring(canvas, engine, tx, rimY, hw);
      case TargetKind.golfCup:
        _paintGolfCup(canvas, engine, tx, rimY, hw, ambientTime, reducedMotion);
      case TargetKind.poolFloat:
        _paintPoolFloat(canvas, engine, tx, rimY, hw);
      case TargetKind.basketballHoop:
        _paintBasketballHoop(canvas, engine, tx, rimY, hw);
      case TargetKind.fishbowl:
        _paintFishbowl(canvas, engine, tx, rimY, hw, ambientTime);
      case TargetKind.porthole:
        _paintPorthole(canvas, engine, tx, rimY, hw);
      case TargetKind.birdbath:
        _paintBirdbath(canvas, engine, tx, rimY, hw);
      case TargetKind.trophyCup:
        _paintTrophyCup(canvas, engine, tx, rimY, hw);
      case TargetKind.jerrycan:
        _paintJerrycan(canvas, engine, tx, rimY, hw);
      case TargetKind.maizeRow:
        _paintMaizeRow(canvas, engine, tx, rimY, hw, ambientTime);
      case TargetKind.waterTank:
        _paintWaterTank(canvas, engine, tx, rimY, hw);
      case TargetKind.acacia:
        _paintAcacia(canvas, engine, tx, rimY, hw, ambientTime);
      case TargetKind.jiko:
        _paintJiko(canvas, engine, tx, rimY, hw, ambientTime, reducedMotion);
      case TargetKind.dhow:
        _paintDhow(canvas, engine, tx, rimY, hw);
    }
    canvas.restore();

    // Render Secondary Dual Target cleanly (e.g. Level 27 Twin Flower Basins)
    if (engine.level.hasDualTarget) {
      final stx = engine.level.secondaryTargetX!;
      final sRimY = engine.level.secondaryTargetRimY!;
      final shw = engine.level.secondaryTargetHalfWidth;
      _paintBirdbath(canvas, engine, stx, sRimY, shw);

      // Progress badge above secondary target
      final pct = '${(engine.secondaryFill * 100).round()}%';
      final tp = TextPainter(
        text: TextSpan(
          text: pct,
          style: TextStyle(
            color: engine.secondaryFill >= 1.0 ? AppColors.mint : AppColors.ink,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(stx, sRimY - 24), width: 42, height: 18),
        const Radius.circular(9),
      );
      canvas.drawRRect(pill, Paint()..color = Colors.white.withValues(alpha: 0.9));
      tp.paint(canvas, Offset(stx - tp.width * 0.5, sRimY - 24 - tp.height * 0.5));
    }
  }

  static void _paintBullseyeAndRipples(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw, {
    bool polish = true,
  }) {
    if (engine.lidOpen && !engine.isWon) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(tx, rimY + 4),
          width: hw * 0.88,
          height: 10,
        ),
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      // Rim shine tick.
      if (polish) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(tx - hw * 0.25, rimY + 1),
            width: hw * 0.55,
            height: 8,
          ),
          math.pi * 1.05,
          math.pi * 0.55,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    for (final r in engine.ripples) {
      final alpha = (1.0 - r.progress).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(tx + r.xOffset * 0.5, rimY + 4),
          width: 8 + r.progress * hw * 1.1,
          height: 3 + r.progress * 10,
        ),
        Paint()
          ..color = (r.isBullseye ? AppColors.gold : Colors.white)
              .withValues(alpha: alpha * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      if (polish) {
        // Foam flecks on the outer ring.
        final foamR = 10 + r.progress * hw * 0.55;
        for (var i = 0; i < 3; i++) {
          final a = r.progress * 6 + i * 2.1;
          canvas.drawCircle(
            Offset(
              tx + r.xOffset * 0.5 + math.cos(a) * foamR,
              rimY + 4 + math.sin(a) * foamR * 0.35,
            ),
            1.6,
            Paint()..color = Colors.white.withValues(alpha: alpha * 0.55),
          );
        }
      }
    }
  }

  static void _paintBush(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
  ) {
    final rustle = engine.ripples.isNotEmpty ? math.sin(ambientTime * 35) * 3.0 : 0.0;
    // Layered lush bush spheres
    for (final offset in [
      Offset(-hw * 0.65, 22),
      Offset(hw * 0.65, 22),
      Offset(-hw * 0.35, 6),
      Offset(hw * 0.35, 6),
      const Offset(0, 18),
    ]) {
      canvas.drawCircle(
        Offset(tx + offset.dx + rustle, rimY + offset.dy + 12),
        hw * 0.56,
        Paint()..color = const Color(0xFF15803D),
      );
    }
    canvas.drawCircle(
      Offset(tx + rustle, rimY + 12),
      hw * 0.62,
      Paint()..color = const Color(0xFF22C55E),
    );
    // Startled butterflies when bush leaves get splashed!
    if (engine.ripples.isNotEmpty) {
      for (var i = 0; i < 2; i++) {
        final bx = tx + math.sin(ambientTime * 5.0 + i * 2.1) * (hw * 0.7);
        final by = rimY - 26 - math.cos(ambientTime * 4.2 + i) * 12.0;
        canvas.drawCircle(Offset(bx - 3, by), 3.2, Paint()..color = const Color(0xFFFDE047));
        canvas.drawCircle(Offset(bx + 3, by), 3.2, Paint()..color = const Color(0xFFF59E0B));
      }
    }
    // Bullseye flowers/target clearing
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 4, hw * 0.85);
  }

  static void _paintPond(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
  ) {
    final pondRect = Rect.fromCenter(
      center: Offset(tx, rimY + 14),
      width: hw * 2.2,
      height: 28,
    );
    canvas.drawOval(pondRect, Paint()..color = const Color(0xFF0EA5E9));
    LiquidSurface.paintBowlLiquid(
      canvas,
      basin: pondRect.deflate(4),
      fill: engine.bowlFill.clamp(0.35, 1.0),
      ambientTime: ambientTime,
      reducedMotion: false,
      polish: true,
      tint: const Color(0xFF38BDF8),
    );
    // Lilypad + cute duck bobbing!
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx - hw * 0.55, rimY + 14), width: 24, height: 10),
      Paint()..color = const Color(0xFF22C55E),
    );
    final duckBob = math.sin(ambientTime * 2.5) * 2.0;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx + hw * 0.5, rimY + 8 + duckBob), width: 18, height: 12),
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawCircle(
      Offset(tx + hw * 0.42, rimY + 1 + duckBob),
      6,
      Paint()..color = const Color(0xFFFACC15),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 8, hw);
  }

  static void _paintCampfire(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
    bool reducedMotion,
  ) {
    // Charred logs
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tx, rimY + 26), width: hw * 1.8, height: 14),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    // Flames shrink as bowlFill approaches 1.0!
    final fireScale = (1.0 - engine.bowlFill * 0.85).clamp(0.15, 1.0);
    final flicker = reducedMotion ? 0.0 : math.sin(ambientTime * 16.0) * 5.0;
    for (final dx in [-18.0, 0.0, 18.0]) {
      final h = (38.0 - dx.abs() * 0.5) * fireScale + flicker * 0.4;
      canvas.drawPath(
        Path()
          ..moveTo(tx + dx - 14, rimY + 22)
          ..quadraticBezierTo(tx + dx, rimY + 22 - h * 1.5, tx + dx + 14, rimY + 22)
          ..close(),
        Paint()..color = const Color(0xFFF97316),
      );
      canvas.drawPath(
        Path()
          ..moveTo(tx + dx - 7, rimY + 22)
          ..quadraticBezierTo(tx + dx, rimY + 22 - h, tx + dx + 7, rimY + 22)
          ..close(),
        Paint()..color = const Color(0xFFFACC15),
      );
    }
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 8, hw);
  }

  static void _paintBottle(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Clear plastic bottle standing on asphalt
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(tx - hw * 0.9, rimY + 14, tx + hw * 0.9, WorldMetrics.floorY),
      const Radius.circular(12),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFE0F2FE));
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // Filling liquid inside bottle!
    final fillH = (WorldMetrics.floorY - (rimY + 18)) * engine.bowlFill;
    if (fillH > 2) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            tx - hw * 0.8,
            WorldMetrics.floorY - fillH,
            tx + hw * 0.8,
            WorldMetrics.floorY - 3,
          ),
          const Radius.circular(8),
        ),
        Paint()..color = AppColors.gold.withValues(alpha: 0.85),
      );
    }
    // Bottle neck opening
    canvas.drawRect(
      Rect.fromCenter(center: Offset(tx, rimY + 6), width: hw * 0.95, height: 14),
      Paint()..color = const Color(0xFFBAE6FD),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintRowboat(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    final hull = Path()
      ..moveTo(tx - hw * 1.3, rimY + 4)
      ..lineTo(tx + hw * 1.3, rimY + 4)
      ..lineTo(tx + hw * 0.95, rimY + 34)
      ..lineTo(tx - hw * 0.95, rimY + 34)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFFB45309));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 4), width: hw * 2.1, height: 18),
      Paint()..color = const Color(0xFF78350F),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintBucket(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    final body = Path()
      ..moveTo(tx - hw, rimY + 4)
      ..lineTo(tx + hw, rimY + 4)
      ..lineTo(tx + hw * 0.78, WorldMetrics.floorY)
      ..lineTo(tx - hw * 0.78, WorldMetrics.floorY)
      ..close();
    canvas.drawPath(body, Paint()..color = AppColors.gold);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 4), width: hw * 2.0, height: 18),
      Paint()..color = const Color(0xFF334155),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintUrinal(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Wall-mounted sleek urinal
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tx, rimY - 22), width: hw * 1.9, height: 92),
        const Radius.circular(20),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 2), width: hw * 1.85, height: 22),
      Paint()..color = const Color(0xFF0C4A6E),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 2), width: hw * 1.85, height: 22),
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintOasis(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 18), width: hw * 2.3, height: 34),
      Paint()..color = const Color(0xFF0EA5E9),
    );
    // Barrel cactus next to spring
    canvas.drawCircle(
      Offset(tx + hw + 28, rimY + 16),
      20,
      Paint()..color = const Color(0xFF16A34A),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 10, hw);
  }

  static void _paintFountain(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Stone pedestal & basin
    canvas.drawRect(
      Rect.fromLTWH(tx - 18, rimY + 12, 36, WorldMetrics.floorY - (rimY + 12)),
      Paint()..color = const Color(0xFFD6D3D1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tx, rimY + 10), width: hw * 2.2, height: 26),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFE7E5E4),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 2), width: hw * 1.95, height: 18),
      Paint()..color = AppColors.waterCyan,
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintSnowPile(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    final melt = (1.0 - engine.bowlFill * 0.35).clamp(0.65, 1.0);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 20 + (1 - melt) * 14), width: hw * 2.2, height: 50 * melt),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 10 + (1 - melt) * 8), width: hw * 1.7, height: 20 * melt),
      Paint()..color = const Color(0xFFBAE6FD),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 6, hw);
  }

  static void _paintSink(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Stainless steel basin & faucet
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tx, rimY + 10), width: hw * 2.1, height: 26),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 3), width: hw * 1.85, height: 18),
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawPath(
      Path()
        ..moveTo(tx + hw * 0.7, rimY + 2)
        ..lineTo(tx + hw * 0.7, rimY - 34)
        ..quadraticBezierTo(tx + hw * 0.4, rimY - 46, tx + hw * 0.2, rimY - 26),
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintTrough(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(tx - hw * 1.05, rimY + 4, tx + hw * 1.05, WorldMetrics.floorY),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 4), width: hw * 2.0, height: 20),
      Paint()..color = const Color(0xFF0EA5E9),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintCrater(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 14), width: hw * 2.3, height: 34),
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 14), width: hw * 1.85, height: 22),
      Paint()..color = const Color(0xFF312E81),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 10, hw);
  }

  static void _paintDrain(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    final grate = Rect.fromCenter(
      center: Offset(tx, rimY + 14),
      width: hw * 2.1,
      height: 22,
    );
    canvas.drawOval(grate, Paint()..color = const Color(0xFF0F172A));
    final barPaint = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = 3;
    for (var dx = -hw * 0.7; dx <= hw * 0.7; dx += 14) {
      canvas.drawLine(
        Offset(tx + dx, rimY + 6),
        Offset(tx + dx, rimY + 22),
        barPaint,
      );
    }
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 10, hw);
  }

  static void _paintCeramicToilet(
    Canvas canvas, {
    required PhysicsEngine engine,
    required RoomThemePalette palette,
    required double tx,
    required double rimY,
    required double hw,
    required double ambientTime,
    required bool reducedMotion,
    required bool polish,
    required bool isRoyalGold,
    required String tapToLiftLabel,
  }) {
    final mainColor = isRoyalGold ? AppColors.gold : palette.porcelainLight;
    final midColor = isRoyalGold ? AppColors.goldLip : palette.porcelainMid;
    final shadowColor =
        isRoyalGold ? const Color(0xFFB45309) : palette.porcelainShadow;

    final pedestal = Path()
      ..moveTo(tx - hw + 10, rimY + 18)
      ..quadraticBezierTo(tx - hw + 18, rimY + 58, tx - hw * 0.55, WorldMetrics.floorY)
      ..lineTo(tx + hw + 22, WorldMetrics.floorY)
      ..lineTo(tx + hw + 22, rimY + 12)
      ..close();
    canvas.drawPath(pedestal, Paint()..color = shadowColor);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tx + hw + 4, rimY - 88, 44, 96),
        const Radius.circular(8),
      ),
      Paint()..color = midColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tx + hw + 1, rimY - 94, 50, 12),
        const Radius.circular(5),
      ),
      Paint()..color = mainColor,
    );

    final bowlCup = Path()
      ..moveTo(tx - hw - 4, rimY + 4)
      ..quadraticBezierTo(tx - hw + 4, rimY + 56, tx, rimY + 56)
      ..quadraticBezierTo(tx + hw + 8, rimY + 56, tx + hw + 8, rimY + 4)
      ..close();
    canvas.drawPath(bowlCup, Paint()..color = midColor);

    final basinRect = Rect.fromCenter(
      center: Offset(tx, rimY + 3),
      width: hw * 1.92,
      height: 24,
    );
    canvas.drawOval(basinRect, Paint()..color = const Color(0xFF0C4A6E));

    final fill = engine.bowlFill;
    LiquidSurface.paintBowlLiquid(
      canvas,
      basin: basinRect,
      fill: fill,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
      polish: polish,
      tint: LiquidSurface.tintForFill(
        fill,
        base: isRoyalGold ? const Color(0xFF92400E) : AppColors.waterDeep,
      ),
    );
    _paintBullseyeAndRipples(
      canvas,
      engine,
      tx,
      rimY,
      hw,
      polish: polish,
    );
    if (engine.isWon) {
      final p = engine.flushAnimProgress;
      final swirlPaint = Paint()
        ..color = Colors.white.withValues(alpha: (1.0 - p * 0.4).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = polish ? 3.2 : 2.8;
      final arms = polish ? 4 : 3;
      for (var arm = 0; arm < arms; arm++) {
        final baseA = p * (polish ? 14.0 : 12.0) + arm * (2 * math.pi / arms);
        final path = Path();
        for (var step = 0; step <= 12; step++) {
          final f = step / 12.0;
          final a = baseA + f * 3.4;
          final rad = hw * (0.9 - f * 0.85) * (1.0 - p * 0.15);
          final px = tx + math.cos(a) * rad;
          final py = rimY + 4 + math.sin(a) * (8.0 + p * 6) * (1.0 - f * 0.5);
          if (step == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        canvas.drawPath(path, swirlPaint);
      }
      if (polish) {
        canvas.drawCircle(
          Offset(tx, rimY + 6),
          4 + p * 10,
          Paint()..color = AppColors.gold.withValues(alpha: (1 - p) * 0.45),
        );
      }
    }

    canvas.drawOval(
      basinRect,
      Paint()
        ..color = mainColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5,
    );
    canvas.drawOval(
      basinRect.inflate(3.2),
      Paint()
        ..color = shadowColor.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Lid hinged at the rear of the rim (opens upward behind the bowl).
    final hinge = Offset(tx + hw * 0.55, rimY - 2);
    if (engine.lidOpen) {
      canvas.save();
      canvas.translate(hinge.dx, hinge.dy);
      canvas.rotate(polish ? -1.05 : -0.15);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-6, -78, 12, 78),
          const Radius.circular(5),
        ),
        Paint()..color = mainColor,
      );
      if (polish) {
        canvas.drawCircle(
          Offset.zero,
          4.5,
          Paint()..color = shadowColor,
        );
      }
      canvas.restore();
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(tx, rimY - 4),
            width: hw * 2.08,
            height: 12,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = mainColor,
      );
      if (polish) {
        canvas.drawCircle(hinge, 4.0, Paint()..color = shadowColor);
      }
      final bounce = reducedMotion ? 0.0 : math.sin(ambientTime * 6.0) * 5.0;
      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(tx, rimY - 42 + bounce),
          width: 118,
          height: 28,
        ),
        const Radius.circular(14),
      );
      canvas.drawRRect(badgeRect, Paint()..color = AppColors.gold);
      final tp = TextPainter(
        text: TextSpan(
          text: tapToLiftLabel,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(tx - tp.width * 0.5, rimY - 42 + bounce - tp.height * 0.5),
      );
    }
  }

  static void _paintHotSpring(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 14), width: hw * 2.3, height: 34),
      Paint()..color = const Color(0xFF57534E),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 12), width: hw * 1.9, height: 24),
      Paint()..color = const Color(0xFF38BDF8),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 6, hw);
  }

  static void _paintGolfCup(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
    bool reducedMotion,
  ) {
    // Flagpole & fluttering red flag
    final flutter = reducedMotion ? 0.0 : math.sin(ambientTime * 7.5) * 4.5;
    canvas.drawLine(
      Offset(tx + hw * 0.5, rimY + 8),
      Offset(tx + hw * 0.5, rimY - 120),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 4,
    );
    canvas.drawPath(
      Path()
        ..moveTo(tx + hw * 0.5, rimY - 120)
        ..quadraticBezierTo(
          tx + hw * 0.5 + 20,
          rimY - 112 + flutter,
          tx + hw * 0.5 + 38,
          rimY - 104 - flutter * 0.5,
        )
        ..lineTo(tx + hw * 0.5, rimY - 88)
        ..close(),
      Paint()..color = AppColors.coral,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 8), width: hw * 2.0, height: 18),
      Paint()..color = const Color(0xFF0F172A),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 4, hw);
  }

  static void _paintPoolFloat(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Pink flamingo inflatable ring!
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 6), width: hw * 2.2, height: 32),
      Paint()..color = const Color(0xFFF43F5E),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 6), width: hw * 1.5, height: 18),
      Paint()..color = const Color(0xFF0284C7),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 2, hw);
  }

  static void _paintBasketballHoop(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Pole & backboard support
    canvas.drawRect(
      Rect.fromLTWH(tx + hw + 18, rimY - 40, 12, WorldMetrics.floorY - (rimY - 40)),
      Paint()..color = const Color(0xFF475569),
    );
    // White net lines (swish sway on swish!)
    final netSway = engine.targetHitPulse * math.sin(engine.elapsedSec * 28.0) * 8.0;
    final netPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2;
    for (var dx = -hw * 0.7; dx <= hw * 0.7; dx += 12) {
      canvas.drawLine(
        Offset(tx + dx, rimY + 4),
        Offset(tx + dx * 0.65 + netSway, rimY + 48),
        netPaint,
      );
    }
    // Orange rim
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 4), width: hw * 1.95, height: 16),
      Paint()
        ..color = const Color(0xFFEA580C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintFishbowl(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
  ) {
    // Wooden stand
    canvas.drawRect(
      Rect.fromLTWH(tx - hw * 0.9, rimY + 56, hw * 1.8, WorldMetrics.floorY - (rimY + 56)),
      Paint()..color = const Color(0xFFB45309),
    );
    // Glass globe
    canvas.drawCircle(
      Offset(tx, rimY + 28),
      hw * 1.15,
      Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.85),
    );
    // Cute swimming orange fish (darts faster when splashed!)
    final fishSpeed = engine.ripples.isNotEmpty ? 6.5 : 2.2;
    final fx = tx + math.sin(ambientTime * fishSpeed) * (hw * 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(fx, rimY + 34), width: 18, height: 10),
      Paint()..color = const Color(0xFFF97316),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 2), width: hw * 1.6, height: 16),
      Paint()..color = const Color(0xFF38BDF8),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintPorthole(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 12), width: hw * 2.2, height: 28),
      Paint()..color = AppColors.gold,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 12), width: hw * 1.8, height: 20),
      Paint()..color = const Color(0xFF0F172A),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY + 6, hw);
  }

  static void _paintBirdbath(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawRect(
      Rect.fromLTWH(tx - 16, rimY + 14, 32, WorldMetrics.floorY - (rimY + 14)),
      Paint()..color = const Color(0xFFD6D3D1),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 6), width: hw * 2.2, height: 24),
      Paint()..color = const Color(0xFFE7E5E4),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 3), width: hw * 1.85, height: 16),
      Paint()..color = AppColors.waterCyan,
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  static void _paintTrophyCup(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    // Pedestal base
    canvas.drawRect(
      Rect.fromLTWH(tx - hw * 0.7, rimY + 56, hw * 1.4, WorldMetrics.floorY - (rimY + 56)),
      Paint()..color = const Color(0xFF78350F),
    );
    // Golden trophy chalice
    final cup = Path()
      ..moveTo(tx - hw, rimY + 4)
      ..lineTo(tx + hw, rimY + 4)
      ..lineTo(tx + hw * 0.45, rimY + 56)
      ..lineTo(tx - hw * 0.45, rimY + 56)
      ..close();
    canvas.drawPath(cup, Paint()..color = AppColors.gold);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY + 4), width: hw * 2.0, height: 18),
      Paint()..color = const Color(0xFFFEF08A),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  /// Yellow jerrycan — bottle hit geometry twin.
  static void _paintJerrycan(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(tx, rimY + 36), width: hw * 1.7, height: 78),
      const Radius.circular(8),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFFACC15));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFFA16207),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(tx + hw * 0.55, rimY + 10), width: 14, height: 22),
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY), width: hw * 0.9, height: 14),
      Paint()..color = const Color(0xFFFEF08A),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw * 0.85);
  }

  /// Maize row — bush hit geometry twin.
  static void _paintMaizeRow(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
  ) {
    for (var i = -2; i <= 2; i++) {
      final x = tx + i * hw * 0.45;
      final sway = math.sin(ambientTime * 2 + i) * 3;
      final stalk = Path()
        ..moveTo(x, rimY + 70)
        ..quadraticBezierTo(x + sway, rimY + 30, x + sway * 0.5, rimY - 8);
      canvas.drawPath(
        stalk,
        Paint()
          ..color = const Color(0xFF65A30D)
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + sway * 0.5, rimY + 6),
          width: 16,
          height: 28,
        ),
        Paint()..color = const Color(0xFFFDE047),
      );
    }
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  /// Rooftop water tank — bucket hit geometry twin.
  static void _paintWaterTank(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tx, rimY + 40), width: hw * 2.1, height: 84),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY), width: hw * 2.05, height: 16),
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawRect(
      Rect.fromLTWH(tx - 4, rimY + 70, 8, WorldMetrics.floorY - rimY - 70),
      Paint()..color = const Color(0xFF57534E),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  /// Acacia canopy — bush hit geometry twin.
  static void _paintAcacia(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
  ) {
    canvas.drawRect(
      Rect.fromCenter(center: Offset(tx, rimY + 50), width: 14, height: 90),
      Paint()..color = const Color(0xFF78350F),
    );
    final canopy = Path()
      ..addOval(Rect.fromCenter(
        center: Offset(tx - hw * 0.35, rimY - 4),
        width: hw * 1.4,
        height: hw * 0.9,
      ))
      ..addOval(Rect.fromCenter(
        center: Offset(tx + hw * 0.3, rimY - 10),
        width: hw * 1.5,
        height: hw,
      ))
      ..addOval(Rect.fromCenter(
        center: Offset(tx, rimY - 18 + math.sin(ambientTime) * 2),
        width: hw * 1.8,
        height: hw * 1.1,
      ));
    canvas.drawPath(canopy, Paint()..color = const Color(0xFF4D7C0F));
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  /// Charcoal jiko — campfire hit geometry twin (steam via hasSteamUpdraft).
  static void _paintJiko(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
    double ambientTime,
    bool reducedMotion,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tx, rimY + 28), width: hw * 1.8, height: 48),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF292524),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(tx, rimY), width: hw * 1.5, height: 14),
      Paint()..color = const Color(0xFF57534E),
    );
    final flicker = reducedMotion ? 0.5 : 0.45 + 0.35 * math.sin(ambientTime * 9);
    canvas.drawCircle(
      Offset(tx, rimY - 6),
      10 + flicker * 4,
      Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      Offset(tx, rimY - 10),
      5 + flicker * 2,
      Paint()..color = const Color(0xFFFDE047),
    );
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }

  /// Coastal dhow — rowboat hit geometry twin.
  static void _paintDhow(
    Canvas canvas,
    PhysicsEngine engine,
    double tx,
    double rimY,
    double hw,
  ) {
    final hull = Path()
      ..moveTo(tx - hw * 1.3, rimY + 18)
      ..quadraticBezierTo(tx, rimY + 52, tx + hw * 1.35, rimY + 12)
      ..lineTo(tx + hw * 1.1, rimY + 8)
      ..quadraticBezierTo(tx, rimY + 28, tx - hw * 1.1, rimY + 14)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFF9A3412));
    canvas.drawLine(
      Offset(tx - 6, rimY + 10),
      Offset(tx - 6, rimY - 70),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 4,
    );
    final sail = Path()
      ..moveTo(tx - 4, rimY - 68)
      ..lineTo(tx + hw * 1.1, rimY - 20)
      ..lineTo(tx - 4, rimY - 8)
      ..close();
    canvas.drawPath(sail, Paint()..color = const Color(0xFFF8FAFC));
    _paintBullseyeAndRipples(canvas, engine, tx, rimY, hw);
  }
}
