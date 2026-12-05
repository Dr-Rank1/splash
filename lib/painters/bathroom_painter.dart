import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Maps screen pointer coordinates into the logical 1000x560 world.
class WorldViewport {
  const WorldViewport._();

  static Rect computeWorldRect(Size canvasSize) {
    const worldAspect = WorldMetrics.width / WorldMetrics.height;
    final canvasAspect = canvasSize.width / math.max(1.0, canvasSize.height);
    if (canvasAspect > worldAspect) {
      final h = canvasSize.height;
      final w = h * worldAspect;
      return Rect.fromLTWH((canvasSize.width - w) * 0.5, 0, w, h);
    } else {
      final w = canvasSize.width;
      final h = w / worldAspect;
      return Rect.fromLTWH(0, (canvasSize.height - h) * 0.5, w, h);
    }
  }

  static Offset toWorld(Offset screenPos, Size canvasSize) {
    final rect = computeWorldRect(sizeOrDefault(canvasSize));
    final sx = rect.width / WorldMetrics.width;
    final sy = rect.height / WorldMetrics.height;
    return Offset(
      (screenPos.dx - rect.left) / sx,
      (screenPos.dy - rect.top) / sy,
    );
  }

  static Size sizeOrDefault(Size s) =>
      (s.width <= 0 || s.height <= 0) ? const Size(800, 450) : s;

  static Offset arrowKnobWorld(PhysicsEngine engine) {
    final origin = engine.nozzleOrigin;
    final rad = engine.effectiveAngleDeg * math.pi / 180.0;
    final len = 52.0 + engine.aimForce * 92.0;
    return Offset(
      origin.dx + math.cos(rad) * len,
      origin.dy - math.sin(rad) * len,
    );
  }
}

/// Renders the multi-theme bathroom scene, moving obstacles, rolling/bobbing
/// toilet with bullseye ring, character expressions, stream ribbons, and callouts.
class BathroomPainter extends CustomPainter {
  BathroomPainter({
    required this.engine,
    required this.palette,
    required this.ambientTime,
    required this.showTrajectoryHint,
    required this.reducedMotion,
    this.isDraggingAim = false,
  });

  final PhysicsEngine engine;
  final RoomThemePalette palette;
  final double ambientTime;
  final bool showTrajectoryHint;
  final bool reducedMotion;
  final bool isDraggingAim;

  @override
  void paint(Canvas canvas, Size size) {
    final worldRect = WorldViewport.computeWorldRect(size);
    final scale = worldRect.width / WorldMetrics.width;
    final floorScreenY = worldRect.top + WorldMetrics.floorY * scale;

    // Full-bleed edge-to-edge wall & floor surround
    final fullWallRect = Rect.fromLTWH(0, 0, size.width, floorScreenY);
    canvas.drawRect(
      fullWallRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.wallTop, palette.wallBottom],
        ).createShader(fullWallRect),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, floorScreenY, size.width, size.height - floorScreenY),
      Paint()..color = palette.floorBase,
    );

    canvas.save();
    canvas.translate(worldRect.left, worldRect.top);
    canvas.scale(scale, scale);

    _paintRoomBackdrop(canvas, worldRect, scale);
    _paintWindowAndLight(canvas);
    _paintDoorTrim(canvas);
    _paintExhaustFanAndWind(canvas);
    _paintTrackIfSliding(canvas);
    _paintDeflectorsAndCurtains(canvas);
    _paintDecals(canvas);
    _paintToilet(canvas);
    _paintCharacter(canvas);
    _paintAimGizmo(canvas);
    _paintStreamAndParticles(canvas);
    _paintBursts(canvas);
    _paintCallouts(canvas);

    canvas.restore();
  }

  void _paintRoomBackdrop(Canvas canvas, Rect worldRect, double scale) {
    final minX = -worldRect.left / scale;
    final maxX = minX + (worldRect.width + worldRect.left * 2) / scale;
    final spanW = maxX - minX;

    // Clean subway tiles extending edge-to-edge
    final groutPaint = Paint()
      ..color = palette.grout.withValues(alpha: 0.72)
      ..strokeWidth = 1.4;
    const tileH = 44.0;
    const tileW = 86.0;
    final firstTileCol = (minX / tileW).floor() - 1;
    for (var row = 0; row * tileH < WorldMetrics.floorY; row++) {
      final y = row * tileH;
      canvas.drawLine(Offset(minX, y), Offset(maxX, y), groutPaint);
      final stagger = row.isOdd ? tileW * 0.5 : 0.0;
      for (var col = firstTileCol; col * tileW + stagger < maxX; col++) {
        final x = col * tileW + stagger;
        canvas.drawLine(Offset(x, y), Offset(x, y + tileH), groutPaint);
      }
    }

    // Wainscoting chair rail
    canvas.drawRect(
      Rect.fromLTWH(minX, 290, spanW, 7),
      Paint()..color = palette.chairRail,
    );

    // Checkerboard / perspective floor accent tiles
    final altPaint = Paint()..color = palette.floorAlt;
    final firstFloorCol = (minX / 72.0).floor() - 1;
    final lastFloorCol = (maxX / 72.0).ceil() + 1;
    for (var col = firstFloorCol; col <= lastFloorCol; col++) {
      if (col.isEven) {
        final x0 = col * 72.0;
        final path = Path()
          ..moveTo(x0, WorldMetrics.floorY)
          ..lineTo(x0 + 72.0, WorldMetrics.floorY)
          ..lineTo(x0 + 84.0, WorldMetrics.height + 60)
          ..lineTo(x0 - 12.0, WorldMetrics.height + 60)
          ..close();
        canvas.drawPath(path, altPaint);
      }
    }

    // Crisp baseboard
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 8),
      Paint()..color = palette.baseboard,
    );

    // Cozy bathmat beneath the character
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(78, WorldMetrics.floorY - 2, 138, 18),
        const Radius.circular(9),
      ),
      Paint()..color = palette.matOuter,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(86, WorldMetrics.floorY + 2, 122, 9),
        const Radius.circular(5),
      ),
      Paint()..color = palette.matInner,
    );
  }

  void _paintWindowAndLight(Canvas canvas) {
    const winRect = Rect.fromLTWH(265, 62, 155, 132);
    canvas.drawRRect(
      RRect.fromRectAndRadius(winRect.inflate(7), const Radius.circular(10)),
      Paint()..color = palette.windowFrame,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(winRect, const Radius.circular(6)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.windowSkyTop, palette.windowSkyBottom],
        ).createShader(winRect),
    );

    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(winRect, const Radius.circular(6)));

    if (palette.isNight) {
      // Stars + Crescent Moon for Moonlight theme
      final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
      for (final s in const [
        Offset(286, 86),
        Offset(325, 102),
        Offset(398, 92),
        Offset(382, 148),
      ]) {
        canvas.drawCircle(s, 1.8, starPaint);
      }
      canvas.drawCircle(
        const Offset(358, 108),
        20,
        Paint()..color = AppColors.gold,
      );
      canvas.drawCircle(
        const Offset(367, 102),
        17,
        Paint()..color = palette.windowSkyTop,
      );
    } else {
      // Bright sun + fluffy drifting clouds for daylight/spa/pastel themes
      canvas.drawCircle(
        const Offset(382, 96),
        17,
        Paint()..color = const Color(0xFFFDE047),
      );
      final drift = reducedMotion ? 0.0 : math.sin(ambientTime * 0.4) * 8.0;
      final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.92);
      canvas.drawCircle(Offset(304 + drift, 128), 16, cloudPaint);
      canvas.drawCircle(Offset(322 + drift, 122), 20, cloudPaint);
      canvas.drawCircle(Offset(342 + drift, 130), 14, cloudPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(290 + drift, 126, 66, 18),
          const Radius.circular(9),
        ),
        cloudPaint,
      );
    }

    // Window cross mullions
    final mullion = Paint()
      ..color = palette.windowFrame
      ..strokeWidth = 5;
    canvas.drawLine(
      Offset(winRect.center.dx, winRect.top),
      Offset(winRect.center.dx, winRect.bottom),
      mullion,
    );
    canvas.drawLine(
      Offset(winRect.left, winRect.center.dy),
      Offset(winRect.right, winRect.center.dy),
      mullion,
    );
    canvas.restore();

    // Soft light shaft
    final beam = Path()
      ..moveTo(winRect.left, winRect.bottom)
      ..lineTo(winRect.right, winRect.bottom)
      ..lineTo(winRect.right + 220, WorldMetrics.floorY)
      ..lineTo(winRect.left + 110, WorldMetrics.floorY)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.sunbeamColor.withValues(alpha: palette.isNight ? 0.10 : 0.25),
            palette.sunbeamColor.withValues(alpha: 0.0),
          ],
        ).createShader(const Rect.fromLTWH(265, 194, 420, 280)),
    );

    // Windowsill + potted plant
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(256, 194, 174, 10),
        const Radius.circular(3),
      ),
      Paint()..color = palette.windowFrame,
    );
    canvas.drawPath(
      Path()
        ..moveTo(286, 194)
        ..lineTo(306, 194)
        ..lineTo(303, 176)
        ..lineTo(289, 176)
        ..close(),
      Paint()..color = const Color(0xFFEA580C),
    );
    canvas.drawOval(
      const Rect.fromLTWH(286, 162, 20, 16),
      Paint()..color = AppColors.mint,
    );

    // Theme signature prop: Rubber Ducky in Pastel Arcade!
    if (palette.theme == BathroomTheme.retroDiner) {
      const duckPos = Offset(404, 185);
      canvas.drawOval(
        Rect.fromCenter(center: duckPos, width: 20, height: 14),
        Paint()..color = const Color(0xFFFACC15),
      );
      canvas.drawCircle(
        duckPos + const Offset(-6, -8),
        7,
        Paint()..color = const Color(0xFFFACC15),
      );
      canvas.drawPath(
        Path()
          ..moveTo(duckPos.dx - 12, duckPos.dy - 8)
          ..lineTo(duckPos.dx - 19, duckPos.dy - 6)
          ..lineTo(duckPos.dx - 12, duckPos.dy - 4)
          ..close(),
        Paint()..color = const Color(0xFFF97316),
      );
    }
  }

  void _paintDoorTrim(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 120, 42, WorldMetrics.floorY - 126),
      Paint()..color = palette.baseboard.withValues(alpha: 0.65),
    );
    canvas.drawRect(
      const Rect.fromLTWH(40, 118, 8, WorldMetrics.floorY - 124),
      Paint()..color = palette.windowFrame,
    );
  }

  void _paintExhaustFanAndWind(Canvas canvas) {
    final draft = engine.currentPhysics.draft;
    const fanCenter = Offset(875, 92);
    canvas.drawCircle(fanCenter, 36, Paint()..color = palette.windowFrame);
    canvas.drawCircle(
      fanCenter,
      29,
      Paint()..color = palette.isNight ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
    );

    final spinSpeed = draft.abs() < 0.02 ? 0.5 : (draft * 11.0);
    final angle = reducedMotion ? 0.4 : ambientTime * spinSpeed;
    canvas.save();
    canvas.translate(fanCenter.dx, fanCenter.dy);
    canvas.rotate(angle);
    final bladeColor = draft.abs() > 0.05
        ? AppColors.azure
        : (palette.isNight ? const Color(0xFF64748B) : const Color(0xFF94A3B8));
    for (var i = 0; i < 4; i++) {
      canvas.rotate(math.pi / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, 3, 8, 22),
          const Radius.circular(4),
        ),
        Paint()..color = bladeColor,
      );
    }
    canvas.drawCircle(Offset.zero, 6, Paint()..color = palette.chairRail);
    canvas.restore();

    if (draft.abs() >= 0.08) {
      final dir = draft > 0 ? 1.0 : -1.0;
      final strength = draft.abs();
      final windPaint = Paint()
        ..color = AppColors.azure.withValues(alpha: 0.35 + 0.30 * strength)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (var i = 0; i < 5; i++) {
        final baseY = 140.0 + i * 52.0;
        final travel = reducedMotion
            ? 0.0
            : ((ambientTime * 190.0 * strength + i * 165.0) % 720.0);
        final startX = dir > 0 ? 170.0 + travel : 890.0 - travel;
        final endX = startX + dir * (48.0 + 34.0 * strength);
        final path = Path()
          ..moveTo(startX, baseY)
          ..quadraticBezierTo((startX + endX) * 0.5, baseY - 7.0, endX, baseY);
        canvas.drawPath(path, windPaint);
        canvas.drawLine(
          Offset(endX, baseY),
          Offset(endX - dir * 8, baseY - 5),
          windPaint,
        );
        canvas.drawLine(
          Offset(endX, baseY),
          Offset(endX - dir * 8, baseY + 5),
          windPaint,
        );
      }
    }
  }

  void _paintTrackIfSliding(Canvas canvas) {
    if (engine.level.toiletSlideAmplitude <= 0) return;
    final minTx = engine.level.toiletX - engine.level.toiletSlideAmplitude - 35;
    final maxTx = engine.level.toiletX + engine.level.toiletSlideAmplitude + 60;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(minTx, WorldMetrics.floorY - 3, maxTx - minTx, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );
  }

  void _paintDeflectorsAndCurtains(Canvas canvas) {
    for (final item in engine.activeDeflectors) {
      final s = item.$1;
      final a = item.$2;
      final b = item.$3;

      if (s.isCurtain) {
        // Hanging shower curtain rod & pleated fabric panel
        canvas.drawLine(
          Offset(a.dx - 16, 40),
          Offset(a.dx + 16, 40),
          Paint()
            ..color = const Color(0xFF64748B)
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          Offset(a.dx, 40),
          a,
          Paint()
            ..color = const Color(0xFF94A3B8)
            ..strokeWidth = 3,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(a.dx - 14, a.dy, b.dx + 14, b.dy),
            const Radius.circular(8),
          ),
          Paint()..color = palette.accent.withValues(alpha: 0.85),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(a.dx - 14, a.dy, b.dx + 14, b.dy),
            const Radius.circular(8),
          ),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        continue;
      }

      final isMirror = s.isMirror;
      final isBumper = s.label.toLowerCase().contains('bumper');
      canvas.drawLine(
        a + const Offset(2, 4),
        b + const Offset(2, 4),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.14)
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = isMirror
              ? AppColors.gold
              : (isBumper ? AppColors.coral : const Color(0xFF64748B))
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = isMirror
              ? const Color(0xFFBAE6FD)
              : (isBumper ? const Color(0xFFFDA4AF) : const Color(0xFFCBD5E1))
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
      if (isMirror) {
        final mid = Offset.lerp(a, b, 0.5)!;
        final tp = TextPainter(
          text: TextSpan(
            text: 'BANK MIRROR',
            style: TextStyle(
              color: palette.isNight ? AppColors.gold : AppColors.ink,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(mid.dx - tp.width * 0.5, mid.dy - 26));
      }
    }
  }

  void _paintDecals(Canvas canvas) {
    for (final d in engine.decals) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(d.x, d.y),
          width: d.radiusX * 2,
          height: d.radiusY * 2,
        ),
        Paint()..color = AppColors.streamEdge.withValues(alpha: 0.55),
      );
    }
  }

  void _paintToilet(Canvas canvas) {
    final tx = engine.currentToiletX;
    final rimY = engine.currentBowlRimY;
    final hw = engine.level.bowlHalfWidth;

    // Toilet paper roll
    final tpX = (tx + hw + 78).clamp(800.0, 938.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tpX, 336), width: 28, height: 34),
        const Radius.circular(6),
      ),
      Paint()..color = palette.porcelainLight,
    );
    canvas.drawRect(
      Rect.fromLTWH(tpX - 10, 344, 16, 22),
      Paint()..color = palette.porcelainMid,
    );

    // Contact shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(tx + 12, WorldMetrics.floorY + 3),
        width: hw * 2.4 + 40,
        height: 16,
      ),
      Paint()..color = Colors.black.withValues(alpha: palette.isNight ? 0.35 : 0.14),
    );

    // Pedestal base
    final pedestal = Path()
      ..moveTo(tx - hw + 10, rimY + 18)
      ..quadraticBezierTo(tx - hw + 18, rimY + 58, tx - hw * 0.55, WorldMetrics.floorY)
      ..lineTo(tx + hw + 22, WorldMetrics.floorY)
      ..lineTo(tx + hw + 22, rimY + 12)
      ..close();
    canvas.drawPath(pedestal, Paint()..color = palette.porcelainShadow);

    // Cistern tank
    final tankRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tx + hw + 4, rimY - 88, 44, 96),
      const Radius.circular(8),
    );
    canvas.drawRRect(tankRect, Paint()..color = palette.porcelainMid);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tx + hw + 1, rimY - 94, 50, 12),
        const Radius.circular(5),
      ),
      Paint()..color = palette.porcelainLight,
    );
    // Flush handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tx + hw - 2, rimY - 72, 18, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );

    // Bowl cup exterior
    final bowlCup = Path()
      ..moveTo(tx - hw - 4, rimY + 4)
      ..quadraticBezierTo(tx - hw + 4, rimY + 56, tx, rimY + 56)
      ..quadraticBezierTo(tx + hw + 8, rimY + 56, tx + hw + 8, rimY + 4)
      ..close();
    canvas.drawPath(bowlCup, Paint()..color = palette.porcelainMid);

    // Bowl basin cavity
    final basinRect = Rect.fromCenter(
      center: Offset(tx, rimY + 3),
      width: hw * 1.92,
      height: 24,
    );
    canvas.drawOval(basinRect, Paint()..color = const Color(0xFF0C4A6E));

    // Dynamic rising bowl water
    final fill = engine.bowlFill;
    final waterColor = Color.lerp(
      AppColors.waterDeep,
      AppColors.waterCyan,
      0.35 + fill * 0.65,
    )!;
    canvas.save();
    canvas.clipPath(Path()..addOval(basinRect));
    final waterRect = Rect.fromCenter(
      center: Offset(tx, rimY + 7 - fill * 4.5),
      width: hw * (1.45 + fill * 0.42),
      height: 14 + fill * 8,
    );
    canvas.drawOval(waterRect, Paint()..color = waterColor.withValues(alpha: 0.90));

    // Center Bullseye target zone indicator!
    if (engine.lidOpen && !engine.isWon) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(tx, rimY + 4),
          width: hw * 0.88,
          height: 11,
        ),
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Expanding ripples
    for (final r in engine.ripples) {
      final alpha = (1.0 - r.progress).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(tx + r.xOffset * 0.55, rimY + 5),
          width: 8 + r.progress * hw * 1.1,
          height: 3 + r.progress * 11,
        ),
        Paint()
          ..color = (r.isBullseye ? AppColors.gold : Colors.white)
              .withValues(alpha: alpha * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Victory swirl
    if (engine.isWon) {
      final p = engine.flushAnimProgress;
      final swirlPaint = Paint()
        ..color = Colors.white.withValues(alpha: (1.0 - p * 0.45).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8;
      for (var arm = 0; arm < 3; arm++) {
        final baseA = p * 12.0 + arm * (2 * math.pi / 3);
        final path = Path();
        for (var step = 0; step <= 10; step++) {
          final f = step / 10.0;
          final a = baseA + f * 3.0;
          final radX = hw * 0.85 * (1.0 - f);
          final radY = 8.0 * (1.0 - f);
          final px = tx + math.cos(a) * radX;
          final py = rimY + 4 + math.sin(a) * radY;
          if (step == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        canvas.drawPath(path, swirlPaint);
      }
    }
    canvas.restore();

    // Porcelain rim outline
    canvas.drawOval(
      basinRect,
      Paint()
        ..color = palette.porcelainLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5,
    );
    // Subtle dark outer stroke so white porcelain pops crisply on white walls!
    canvas.drawOval(
      basinRect.inflate(3.2),
      Paint()
        ..color = palette.porcelainShadow.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Lid
    if (engine.lidOpen) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(tx + hw - 4, rimY - 76, 11, 76),
          const Radius.circular(5),
        ),
        Paint()..color = palette.porcelainLight,
      );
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
        Paint()..color = palette.porcelainLight,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(tx, rimY - 4),
            width: hw * 2.08,
            height: 12,
          ),
          const Radius.circular(6),
        ),
        Paint()
          ..color = AppColors.coral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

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
        text: const TextSpan(
          text: 'TAP TO LIFT!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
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

  void _paintCharacter(Canvas canvas) {
    final leanDeg = (engine.effectiveAngleDeg - 28.0) * 0.22;
    final leanRad = leanDeg * math.pi / 180.0;
    final urgentHop =
        (!reducedMotion && engine.patience < 0.34 && !engine.isFlowing)
            ? math.sin(ambientTime * 16.0).abs() * 5.0
            : 0.0;
    final breathe = reducedMotion ? 0.0 : math.sin(ambientTime * 2.4) * 1.8;

    const baseX = WorldMetrics.characterX;
    final footY = WorldMetrics.floorY - urgentHop;

    final pantPaint = Paint()..color = palette.pajamaSecondary;
    final slipperPaint = Paint()..color = palette.pajamaPrimary;

    // Legs & slippers
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseX - 18, footY - 82, 16, 76),
        const Radius.circular(7),
      ),
      pantPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseX - 20, footY - 12, 26, 12),
        const Radius.circular(6),
      ),
      slipperPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseX + 2, footY - 82, 16, 76),
        const Radius.circular(7),
      ),
      Paint()..color = palette.pajamaPrimary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseX + 2, footY - 12, 28, 12),
        const Radius.circular(6),
      ),
      slipperPaint,
    );

    canvas.save();
    canvas.translate(baseX, footY - 80);
    canvas.rotate(-leanRad);

    // Pajama shirt
    final shirtRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-22, -74 + breathe, 44, 78),
      const Radius.circular(14),
    );
    canvas.drawRRect(shirtRect, Paint()..color = palette.pajamaPrimary);
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 3.0;
    for (final sx in [-12.0, 0.0, 12.0]) {
      canvas.drawLine(
        Offset(sx, -70 + breathe),
        Offset(sx, -2 + breathe),
        stripePaint,
      );
    }

    // Arm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, -56 + breathe, 24, 13),
        const Radius.circular(6),
      ),
      Paint()..color = palette.pajamaSecondary,
    );
    canvas.drawCircle(
      Offset(33, -49 + breathe),
      6.5,
      Paint()..color = const Color(0xFFF3C3A1),
    );

    // Neck & Head
    canvas.drawRect(
      Rect.fromLTWH(-7, -86 + breathe, 14, 16),
      Paint()..color = const Color(0xFFE9B590),
    );
    final headCenter = Offset(2, -110 + breathe);
    canvas.drawCircle(
      headCenter,
      27,
      Paint()..color = const Color(0xFFF5C6A5),
    );

    // Hair
    final hairPaint = Paint()..color = const Color(0xFF282038);
    final hairPath = Path()
      ..moveTo(headCenter.dx - 26, headCenter.dy - 4)
      ..quadraticBezierTo(
        headCenter.dx - 22,
        headCenter.dy - 36,
        headCenter.dx + 4,
        headCenter.dy - 34,
      )
      ..lineTo(headCenter.dx + 14, headCenter.dy - 41)
      ..lineTo(headCenter.dx + 18, headCenter.dy - 29)
      ..lineTo(headCenter.dx + 29, headCenter.dy - 22)
      ..quadraticBezierTo(
        headCenter.dx + 22,
        headCenter.dy - 14,
        headCenter.dx - 8,
        headCenter.dy - 16,
      )
      ..close();
    canvas.drawPath(hairPath, hairPaint);

    // Expressions
    final eyeCenter = Offset(headCenter.dx + 11, headCenter.dy - 2);
    if (engine.isWon) {
      canvas.drawArc(
        Rect.fromCenter(center: eyeCenter, width: 11, height: 8),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF1F1930)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(headCenter.dx + 10, headCenter.dy + 10),
          width: 14,
          height: 10,
        ),
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF8C3B3B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    } else if (engine.failReason != FailReason.none) {
      canvas.drawCircle(eyeCenter, 5.0, Paint()..color = Colors.white);
      canvas.drawCircle(eyeCenter, 2.2, Paint()..color = const Color(0xFF1F1930));
      canvas.drawCircle(
        Offset(headCenter.dx + 6, headCenter.dy + 8),
        5.5,
        Paint()..color = AppColors.coral.withValues(alpha: 0.45),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(headCenter.dx + 12, headCenter.dy + 14),
          width: 7,
          height: 9,
        ),
        Paint()..color = const Color(0xFF5A2525),
      );
    } else {
      canvas.drawCircle(eyeCenter, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        eyeCenter + const Offset(1.5, 0),
        2.1,
        Paint()..color = const Color(0xFF1F1930),
      );
      if (palette.isNight || !engine.isFlowing) {
        final lidDrop = palette.isNight ? 0.55 : 0.25;
        canvas.drawRect(
          Rect.fromLTWH(
            eyeCenter.dx - 5,
            eyeCenter.dy - 5,
            10,
            10 * lidDrop,
          ),
          Paint()..color = const Color(0xFFE7B08A),
        );
      }
      if (engine.patience < 0.34) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(headCenter.dx - 11, headCenter.dy - 8),
            width: 5,
            height: 8,
          ),
          Paint()..color = AppColors.waterCyan,
        );
      }
    }

    canvas.restore();
  }

  void _paintAimGizmo(Canvas canvas) {
    if (engine.isWon || engine.failReason != FailReason.none) return;

    final origin = engine.nozzleOrigin;
    final knob = WorldViewport.arrowKnobWorld(engine);

    canvas.drawArc(
      Rect.fromCircle(center: origin, radius: 74),
      -WorldMetrics.maxAngleDeg * math.pi / 180.0,
      (WorldMetrics.maxAngleDeg - WorldMetrics.minAngleDeg) * math.pi / 180.0,
      false,
      Paint()
        ..color = palette.accent.withValues(alpha: isDraggingAim ? 0.5 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    if (showTrajectoryHint) {
      final pts = engine.computeSightStub();
      for (var i = 1; i < pts.length; i++) {
        final alpha = (1.0 - i / pts.length) * 0.78;
        canvas.drawCircle(
          pts[i],
          3.2,
          Paint()..color = AppColors.azure.withValues(alpha: alpha),
        );
      }
    }

    final arrowColor = Color.lerp(
      AppColors.azure,
      AppColors.gold,
      engine.aimForce,
    )!;
    canvas.drawLine(
      origin,
      knob,
      Paint()
        ..color = arrowColor.withValues(alpha: isDraggingAim ? 0.98 : 0.85)
        ..strokeWidth = 4.8
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      knob,
      isDraggingAim ? 14.0 : 11.5,
      Paint()..color = arrowColor.withValues(alpha: 0.24),
    );
    canvas.drawCircle(knob, 7.5, Paint()..color = arrowColor);
    canvas.drawCircle(knob, 3.5, Paint()..color = Colors.white);

    if (isDraggingAim) {
      final tagText =
          '${engine.aimAngleDeg.round()}° • ${(engine.aimForce * 100).round()}%';
      final tp = TextPainter(
        text: TextSpan(
          text: tagText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final badgePos = knob + const Offset(0, -24);
      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: badgePos,
          width: tp.width + 14,
          height: tp.height + 8,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(pill, Paint()..color = AppColors.ink);
      tp.paint(
        canvas,
        Offset(badgePos.dx - tp.width * 0.5, badgePos.dy - tp.height * 0.5),
      );
    }
  }

  void _paintStreamAndParticles(Canvas canvas) {
    final pts = engine.particles;
    if (pts.isEmpty) return;

    if (engine.currentPhysics.spread < 0.48) {
      final ribbonPaint = Paint()
        ..color = AppColors.streamEdge.withValues(alpha: 0.78)
        ..strokeWidth = 6.2
        ..strokeCap = StrokeCap.round;
      final corePaint = Paint()
        ..color = AppColors.streamCore.withValues(alpha: 0.95)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round;

      for (var i = 1; i < pts.length; i++) {
        final a = pts[i - 1];
        final b = pts[i];
        if (a.emissionId == b.emissionId && (b.seq - a.seq).abs() <= 2) {
          final distSq = (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
          if (distSq < 1900.0) {
            final pA = Offset(a.x, a.y);
            final pB = Offset(b.x, b.y);
            canvas.drawLine(pA, pB, ribbonPaint);
            canvas.drawLine(pA, pB, corePaint);
          }
        }
      }
    }

    final outerDrop = Paint()..color = AppColors.streamEdge;
    final innerDrop = Paint()..color = AppColors.streamCore;
    for (final p in pts) {
      final c = Offset(p.x, p.y);
      canvas.drawCircle(c, p.radius, outerDrop);
      canvas.drawCircle(c, p.radius * 0.55, innerDrop);
    }
  }

  void _paintBursts(Canvas canvas) {
    for (final b in engine.bursts) {
      canvas.drawCircle(
        Offset(b.x, b.y),
        b.radius * b.life.clamp(0.3, 1.0),
        Paint()..color = b.color.withValues(alpha: b.life.clamp(0.0, 1.0)),
      );
    }
  }

  void _paintCallouts(Canvas canvas) {
    for (final c in engine.callouts) {
      final alpha = c.life.clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: c.text,
          style: TextStyle(
            color: c.color.withValues(alpha: alpha),
            fontSize: 13,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.35 * alpha),
                offset: const Offset(0, 1.5),
                blurRadius: 2,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(c.x - tp.width * 0.5, c.y));
    }
  }

  @override
  bool shouldRepaint(covariant BathroomPainter oldDelegate) => true;
}
