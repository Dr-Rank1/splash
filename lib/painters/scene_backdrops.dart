import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Renders full-bleed atmospheric backdrops for all 16 distinct level worlds.
class SceneBackdropRenderer {
  const SceneBackdropRenderer._();

  static (Color skyTop, Color skyBottom, Color groundBase, Color groundAlt)
      edgeColorsFor(LevelScene scene, RoomThemePalette fallback) {
    return switch (scene) {
      LevelScene.bathroom => (
          fallback.wallTop,
          fallback.wallBottom,
          fallback.floorBase,
          fallback.floorAlt,
        ),
      LevelScene.park => (
          const Color(0xFFBAE6FD),
          const Color(0xFFE0F2FE),
          const Color(0xFF86EFAC),
          const Color(0xFF4ADE80),
        ),
      LevelScene.forestPond => (
          const Color(0xFF7DD3FC),
          const Color(0xFFDCFCE7),
          const Color(0xFF4ADE80),
          const Color(0xFF22C55E),
        ),
      LevelScene.campfire => (
          const Color(0xFF1E293B),
          const Color(0xFF334155),
          const Color(0xFF3F6212),
          const Color(0xFF365314),
        ),
      LevelScene.roadside => (
          const Color(0xFF93C5FD),
          const Color(0xFFFEF3C7),
          const Color(0xFF94A3B8),
          const Color(0xFF64748B),
        ),
      LevelScene.pier => (
          const Color(0xFF38BDF8),
          const Color(0xFFE0F2FE),
          const Color(0xFF0284C7),
          const Color(0xFF0369A1),
        ),
      LevelScene.construction => (
          const Color(0xFFBAE6FD),
          const Color(0xFFF1F5F9),
          const Color(0xFFD6D3D1),
          const Color(0xFFA8A29E),
        ),
      LevelScene.restroom => (
          const Color(0xFFF8FAFC),
          const Color(0xFFE2E8F0),
          const Color(0xFFF1F5F9),
          const Color(0xFFCBD5E1),
        ),
      LevelScene.desert => (
          const Color(0xFF7DD3FC),
          const Color(0xFFFEF08A),
          const Color(0xFFFDE047),
          const Color(0xFFFACC15),
        ),
      LevelScene.courtyard => (
          const Color(0xFFBAE6FD),
          const Color(0xFFFAF5FF),
          const Color(0xFFF5F5F4),
          const Color(0xFFE7E5E4),
        ),
      LevelScene.snow => (
          const Color(0xFFCBD5E1),
          const Color(0xFFF1F5F9),
          const Color(0xFFFFFFFF),
          const Color(0xFFE0F2FE),
        ),
      LevelScene.kitchen => (
          const Color(0xFFFFFBEB),
          const Color(0xFFFEF3C7),
          const Color(0xFFFAFAF9),
          const Color(0xFFFED7AA),
        ),
      LevelScene.festival => (
          const Color(0xFF93C5FD),
          const Color(0xFFFCE7F3),
          const Color(0xFF86EFAC),
          const Color(0xFF6EE7B7),
        ),
      LevelScene.moon => (
          const Color(0xFF0F172A),
          const Color(0xFF1E293B),
          const Color(0xFFCBD5E1),
          const Color(0xFF94A3B8),
        ),
      LevelScene.alley => (
          const Color(0xFF475569),
          const Color(0xFF64748B),
          const Color(0xFF334155),
          const Color(0xFF1E293B),
        ),
      LevelScene.palace => (
          const Color(0xFFFFF7ED),
          const Color(0xFFFEF3C7),
          const Color(0xFFEF4444),
          const Color(0xFFDC2626),
        ),
      LevelScene.volcano => (
          const Color(0xFFFED7AA),
          const Color(0xFFFEE2E2),
          const Color(0xFF78716C),
          const Color(0xFF57534E),
        ),
      LevelScene.golfCourse => (
          const Color(0xFF7DD3FC),
          const Color(0xFFE0F2FE),
          const Color(0xFF4ADE80),
          const Color(0xFF22C55E),
        ),
      LevelScene.poolParty => (
          const Color(0xFFBAE6FD),
          const Color(0xFFF0F9FF),
          const Color(0xFF38BDF8),
          const Color(0xFF0EA5E9),
        ),
      LevelScene.basketballCourt => (
          const Color(0xFFBAE6FD),
          const Color(0xFFFEF3C7),
          const Color(0xFFEA580C),
          const Color(0xFF9A3412),
        ),
      LevelScene.aquarium => (
          const Color(0xFFF0F9FF),
          const Color(0xFFE0F2FE),
          const Color(0xFFF1F5F9),
          const Color(0xFFE2E8F0),
        ),
      LevelScene.submarine => (
          const Color(0xFF38BDF8),
          const Color(0xFFBAE6FD),
          const Color(0xFF0284C7),
          const Color(0xFF0369A1),
        ),
      LevelScene.treehouse => (
          const Color(0xFFBAE6FD),
          const Color(0xFFDCFCE7),
          const Color(0xFF86EFAC),
          const Color(0xFF4ADE80),
        ),
      LevelScene.stadium => (
          const Color(0xFFE0F2FE),
          const Color(0xFFFEF9C3),
          const Color(0xFF22C55E),
          const Color(0xFF16A34A),
        ),
      LevelScene.matatuStage => (
          const Color(0xFF7DD3FC),
          const Color(0xFFFEF08A),
          const Color(0xFFA8A29E),
          const Color(0xFF78716C),
        ),
      LevelScene.shambaDawn => (
          const Color(0xFFFDBA74),
          const Color(0xFFFEF3C7),
          const Color(0xFF86EFAC),
          const Color(0xFF4ADE80),
        ),
      LevelScene.nairobiRooftop => (
          const Color(0xFFBAE6FD),
          const Color(0xFFE0F2FE),
          const Color(0xFF94A3B8),
          const Color(0xFF64748B),
        ),
      LevelScene.savannahAcacia => (
          const Color(0xFFFDE68A),
          const Color(0xFFFEF3C7),
          const Color(0xFFD97706),
          const Color(0xFFB45309),
        ),
      LevelScene.jikoKitchen => (
          const Color(0xFFFFF7ED),
          const Color(0xFFFED7AA),
          const Color(0xFF78716C),
          const Color(0xFF57534E),
        ),
      LevelScene.mombasaHarbor => (
          const Color(0xFF38BDF8),
          const Color(0xFFE0F2FE),
          const Color(0xFF0EA5E9),
          const Color(0xFF0284C7),
        ),
    };
  }

  static void paintBackdrop(
    Canvas canvas, {
    required LevelScene scene,
    required RoomThemePalette palette,
    required double minX,
    required double maxX,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    final spanW = maxX - minX;
    final colors = edgeColorsFor(scene, palette);
    final groundColor = colors.$3;
    final groundAlt = colors.$4;

    switch (scene) {
      case LevelScene.bathroom:
      case LevelScene.restroom:
      case LevelScene.kitchen:
        _paintTiledInterior(
          canvas,
          scene: scene,
          palette: palette,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          groundAlt: groundAlt,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.park:
      case LevelScene.forestPond:
      case LevelScene.festival:
        _paintOutdoorGreen(
          canvas,
          scene: scene,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          groundAlt: groundAlt,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.campfire:
        _paintNightCamp(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.roadside:
        _paintRoadside(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.pier:
        _paintOceanPier(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.construction:
        _paintConstruction(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
        );
      case LevelScene.desert:
        _paintDesert(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
        );
      case LevelScene.courtyard:
        _paintCourtyard(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          groundAlt: groundAlt,
        );
      case LevelScene.snow:
        _paintSnowPeak(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.moon:
        _paintMoonSurface(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
        );
      case LevelScene.alley:
        _paintRainyAlley(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.palace:
        _paintRoyalPalace(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
        );
      case LevelScene.volcano:
        _paintVolcano(canvas, minX: minX, maxX: maxX, spanW: spanW);
      case LevelScene.golfCourse:
        _paintGolfCourse(canvas, minX: minX, maxX: maxX, spanW: spanW);
      case LevelScene.poolParty:
        _paintPoolParty(canvas, minX: minX, maxX: maxX, spanW: spanW);
      case LevelScene.basketballCourt:
        _paintBasketballCourt(canvas, minX: minX, maxX: maxX, spanW: spanW);
      case LevelScene.aquarium:
        _paintAquariumRoom(canvas, minX: minX, maxX: maxX, spanW: spanW, groundAlt: groundAlt);
      case LevelScene.submarine:
        _paintSubmarineDeck(canvas, minX: minX, maxX: maxX, spanW: spanW, ambientTime: ambientTime, reducedMotion: reducedMotion);
      case LevelScene.treehouse:
        _paintTreehouse(canvas, minX: minX, maxX: maxX, spanW: spanW);
      case LevelScene.stadium:
        _paintStadium(canvas, minX: minX, maxX: maxX, spanW: spanW);
      case LevelScene.matatuStage:
        _paintRoadside(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
        _paintMatatuSilhouette(canvas, ambientTime);
      case LevelScene.shambaDawn:
        _paintOutdoorGreen(
          canvas,
          scene: LevelScene.park,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          groundAlt: groundAlt,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.nairobiRooftop:
        _paintConstruction(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
        );
      case LevelScene.savannahAcacia:
        _paintDesert(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
        );
      case LevelScene.jikoKitchen:
        _paintTiledInterior(
          canvas,
          scene: LevelScene.kitchen,
          palette: palette,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          groundBase: groundColor,
          groundAlt: groundAlt,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
      case LevelScene.mombasaHarbor:
        _paintOceanPier(
          canvas,
          minX: minX,
          maxX: maxX,
          spanW: spanW,
          ambientTime: ambientTime,
          reducedMotion: reducedMotion,
        );
    }

    if (!reducedMotion) {
      _paintAnimatedCameo(canvas, scene: scene, ambientTime: ambientTime);
    }
  }

  static void _paintMatatuSilhouette(Canvas canvas, double ambientTime) {
    final x = 220.0 + math.sin(ambientTime * 0.6) * 8;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, 300, 120, 48),
      const Radius.circular(10),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF16A34A));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 10, 308, 40, 22),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.7),
    );
    canvas.drawCircle(Offset(x + 28, 352), 12, Paint()..color = const Color(0xFF1E293B));
    canvas.drawCircle(Offset(x + 96, 352), 12, Paint()..color = const Color(0xFF1E293B));
  }

  static void _paintAnimatedCameo(
    Canvas canvas, {
    required LevelScene scene,
    required double ambientTime,
  }) {
    switch (scene) {
      case LevelScene.roadside:
      case LevelScene.matatuStage:
        // Distant passing car headlights along highway horizon
        final carX = (ambientTime * 165.0) % 1160.0 - 80.0;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(carX, 345, 58, 22),
            const Radius.circular(8),
          ),
          Paint()..color = const Color(0xFF475569).withValues(alpha: 0.45),
        );
        canvas.drawCircle(
          Offset(carX + 54, 358),
          14,
          Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.35),
        );
      case LevelScene.aquarium:
        // Glowing drifting jellyfish in background tank
        for (var i = 0; i < 2; i++) {
          final jx = 300.0 + i * 240.0 + math.sin(ambientTime * 0.7 + i) * 28;
          final jy = 160.0 + math.cos(ambientTime * 1.1 + i) * 35;
          canvas.drawArc(
            Rect.fromCenter(center: Offset(jx, jy), width: 28, height: 22),
            math.pi,
            math.pi,
            true,
            Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.38),
          );
        }
      case LevelScene.pier:
        // Distant tiny white sailboat gliding across horizon
        final boatX = (ambientTime * 28.0) % 1060.0 - 30.0;
        canvas.drawPath(
          Path()
            ..moveTo(boatX, 315)
            ..lineTo(boatX + 18, 282)
            ..lineTo(boatX + 26, 315)
            ..close(),
          Paint()..color = Colors.white.withValues(alpha: 0.8),
        );
      case LevelScene.forestPond:
        // Zipping dragonflies over reeds
        final dx = 420.0 + math.sin(ambientTime * 2.3) * 95.0;
        final dy = 240.0 + math.cos(ambientTime * 3.4) * 22.0;
        canvas.drawLine(
          Offset(dx - 8, dy),
          Offset(dx + 8, dy),
          Paint()
            ..color = const Color(0xFF0EA5E9).withValues(alpha: 0.65)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      case LevelScene.restroom:
        // Subway train silhouette flicker behind upper frosted band
        final trX = (ambientTime * 290.0) % 1400.0 - 200.0;
        canvas.drawRect(
          Rect.fromLTWH(trX, 75, 190, 40),
          Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.14),
        );
      default:
        break;
    }
  }

  static void _paintTiledInterior(
    Canvas canvas, {
    required LevelScene scene,
    required RoomThemePalette palette,
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
    required Color groundAlt,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    final groutColor = scene == LevelScene.kitchen
        ? const Color(0xFFFDE68A)
        : (scene == LevelScene.restroom
            ? const Color(0xFFCBD5E1)
            : palette.grout);
    final groutPaint = Paint()
      ..color = groutColor.withValues(alpha: 0.72)
      ..strokeWidth = 1.4;
    const tileH = 44.0;
    const tileW = 86.0;
    final firstCol = (minX / tileW).floor() - 1;
    for (var row = 0; row * tileH < WorldMetrics.floorY; row++) {
      final y = row * tileH;
      canvas.drawLine(Offset(minX, y), Offset(maxX, y), groutPaint);
      final stagger = row.isOdd ? tileW * 0.5 : 0.0;
      for (var col = firstCol; col * tileW + stagger < maxX; col++) {
        final x = col * tileW + stagger;
        canvas.drawLine(Offset(x, y), Offset(x, y + tileH), groutPaint);
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(minX, 290, spanW, 7),
      Paint()..color = palette.chairRail,
    );

    if (scene == LevelScene.kitchen) {
      // Kitchen cabinets & counter backdrop on right!
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(680, 355, 220, 115),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF92400E),
      );
      canvas.drawRect(
        const Rect.fromLTWH(672, 348, 236, 12),
        Paint()..color = const Color(0xFFE2E8F0),
      );
    } else if (scene == LevelScene.restroom) {
      // Restroom stall divider panels
      canvas.drawRect(
        const Rect.fromLTWH(560, 140, 12, 310),
        Paint()..color = const Color(0xFF94A3B8),
      );
    } else {
      // Window with clouds or moon
      _paintWindow(canvas, palette, ambientTime, reducedMotion);
    }

    _paintCheckerFloor(
      canvas,
      minX: minX,
      maxX: maxX,
      spanW: spanW,
      altColor: groundAlt,
      baseboardColor: palette.baseboard,
    );

    if (scene == LevelScene.bathroom) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(78, WorldMetrics.floorY - 2, 138, 18),
          const Radius.circular(9),
        ),
        Paint()..color = palette.matOuter,
      );
    }
  }

  static void _paintWindow(
    Canvas canvas,
    RoomThemePalette palette,
    double ambientTime,
    bool reducedMotion,
  ) {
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
      canvas.drawCircle(
        const Offset(382, 96),
        17,
        Paint()..color = const Color(0xFFFDE047),
      );
      final drift = reducedMotion ? 0.0 : math.sin(ambientTime * 0.4) * 8.0;
      final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.92);
      canvas.drawCircle(Offset(312 + drift, 128), 18, cloudPaint);
      canvas.drawCircle(Offset(332 + drift, 124), 16, cloudPaint);
    }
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
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(256, 194, 174, 10),
        const Radius.circular(3),
      ),
      Paint()..color = palette.windowFrame,
    );
  }

  static void _paintCheckerFloor(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color altColor,
    required Color baseboardColor,
  }) {
    final altPaint = Paint()..color = altColor;
    final firstCol = (minX / 72.0).floor() - 1;
    final lastCol = (maxX / 72.0).ceil() + 1;
    for (var col = firstCol; col <= lastCol; col++) {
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
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 8),
      Paint()..color = baseboardColor,
    );
  }

  static void _paintOutdoorGreen(
    Canvas canvas, {
    required LevelScene scene,
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
    required Color groundAlt,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    // Sunny sky clouds
    final drift = reducedMotion ? 0.0 : (ambientTime * 14.0) % 240.0;
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (final cx in [180.0, 480.0, 790.0]) {
      final x = ((cx + drift) % 1050.0) - 50.0;
      canvas.drawCircle(Offset(x, 96), 24, cloudPaint);
      canvas.drawCircle(Offset(x + 24, 88), 28, cloudPaint);
      canvas.drawCircle(Offset(x + 48, 98), 20, cloudPaint);
    }
    canvas.drawCircle(
      const Offset(870, 84),
      32,
      Paint()..color = const Color(0xFFFDE047),
    );

    // Distant rolling hills
    final hillPath = Path()
      ..moveTo(minX, WorldMetrics.floorY)
      ..quadraticBezierTo(240, 320, 480, WorldMetrics.floorY)
      ..quadraticBezierTo(740, 330, maxX, WorldMetrics.floorY)
      ..close();
    canvas.drawPath(hillPath, Paint()..color = const Color(0xFFA7F3D0));

    if (scene == LevelScene.park) {
      // Park bench behind player & lamppost!
      canvas.drawRect(
        const Rect.fromLTWH(280, 310, 8, 160),
        Paint()..color = const Color(0xFF475569),
      );
      canvas.drawCircle(
        const Offset(284, 304),
        14,
        Paint()..color = const Color(0xFFFEF08A),
      );
      // Park bench
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(220, 415, 110, 14),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFB45309),
      );
      canvas.drawRect(
        const Rect.fromLTWH(232, 429, 8, 41),
        Paint()..color = const Color(0xFF334155),
      );
      canvas.drawRect(
        const Rect.fromLTWH(310, 429, 8, 41),
        Paint()..color = const Color(0xFF334155),
      );
    } else if (scene == LevelScene.forestPond) {
      // Pine trees along background
      for (final tx in [90.0, 290.0, 450.0, 890.0]) {
        canvas.drawRect(
          Rect.fromLTWH(tx - 8, 370, 16, 100),
          Paint()..color = const Color(0xFF78350F),
        );
        for (var tier = 0; tier < 3; tier++) {
          final topY = 230.0 + tier * 42.0;
          final w = 44.0 + tier * 16.0;
          canvas.drawPath(
            Path()
              ..moveTo(tx, topY)
              ..lineTo(tx + w, topY + 65)
              ..lineTo(tx - w, topY + 65)
              ..close(),
            Paint()..color = const Color(0xFF15803D),
          );
        }
      }
    } else if (scene == LevelScene.festival) {
      // Festival bunting pennant flags across top!
      final rope = Paint()
        ..color = const Color(0xFF64748B)
        ..strokeWidth = 2.5;
      canvas.drawLine(Offset(minX, 88), Offset(maxX, 112), rope);
      const colors = [
        AppColors.coral,
        AppColors.gold,
        AppColors.azure,
        AppColors.mint,
      ];
      for (var i = 0; i < 16; i++) {
        final fx = 60.0 + i * 56.0;
        final fy = 88.0 + (fx / 1000.0) * 24.0;
        canvas.drawPath(
          Path()
            ..moveTo(fx, fy)
            ..lineTo(fx + 24, fy + 1)
            ..lineTo(fx + 12, fy + 26)
            ..close(),
          Paint()..color = colors[i % colors.length],
        );
      }
    }

    // Lush grass turf strip
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 12),
      Paint()..color = groundAlt,
    );
  }

  static void _paintNightCamp(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    // Twinkling stars
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (final s in const [
      Offset(120, 75),
      Offset(260, 110),
      Offset(420, 65),
      Offset(590, 95),
      Offset(740, 72),
      Offset(880, 118),
    ]) {
      canvas.drawCircle(s, 2.2, starPaint);
    }

    // Dark pine silhouettes & pitched tent on left
    for (final tx in [270.0, 410.0, 880.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(tx, 220)
          ..lineTo(tx + 55, WorldMetrics.floorY)
          ..lineTo(tx - 55, WorldMetrics.floorY)
          ..close(),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.55),
      );
    }
    // Tent
    canvas.drawPath(
      Path()
        ..moveTo(290, 345)
        ..lineTo(380, WorldMetrics.floorY)
        ..lineTo(205, WorldMetrics.floorY)
        ..close(),
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 4, spanW, 10),
      Paint()..color = const Color(0xFF4D7C0F),
    );
  }

  static void _paintRoadside(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    // Distant mountains
    canvas.drawPath(
      Path()
        ..moveTo(minX, WorldMetrics.floorY)
        ..lineTo(200, 290)
        ..lineTo(420, 390)
        ..lineTo(660, 270)
        ..lineTo(maxX, WorldMetrics.floorY)
        ..close(),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    // Highway guardrail & dashed yellow line
    canvas.drawRect(
      Rect.fromLTWH(minX, 418, spanW, 12),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY, spanW, 18),
      Paint()..color = const Color(0xFF64748B),
    );
    for (var x = minX; x < maxX; x += 68.0) {
      canvas.drawRect(
        Rect.fromLTWH(x, WorldMetrics.floorY + 34, 34, 6),
        Paint()..color = AppColors.gold,
      );
    }
  }

  static void _paintOceanPier(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    // Bright ocean horizon waves
    final waveY = WorldMetrics.floorY - 36.0;
    canvas.drawRect(
      Rect.fromLTWH(minX, waveY, spanW, 140),
      Paint()..color = const Color(0xFF0EA5E9),
    );
    final crestPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    final shift = reducedMotion ? 0.0 : math.sin(ambientTime * 2.0) * 14.0;
    for (var x = minX; x < maxX; x += 80.0) {
      canvas.drawArc(
        Rect.fromLTWH(x + shift, waveY - 6, 60, 18),
        0,
        math.pi,
        false,
        crestPaint,
      );
    }

    // Wooden pier deck on the left where the sailor stands
    canvas.drawRect(
      const Rect.fromLTWH(0, WorldMetrics.floorY - 6, 300, 18),
      Paint()..color = const Color(0xFFB45309),
    );
    for (final px in [40.0, 145.0, 260.0]) {
      canvas.drawRect(
        Rect.fromLTWH(px, WorldMetrics.floorY + 12, 18, 90),
        Paint()..color = const Color(0xFF78350F),
      );
    }
  }

  static void _paintConstruction(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
  }) {
    // Yellow crane arm in sky
    canvas.drawLine(
      const Offset(80, 120),
      const Offset(680, 72),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = 8,
    );
    canvas.drawLine(
      const Offset(240, 108),
      const Offset(240, WorldMetrics.floorY),
      Paint()
        ..color = AppColors.goldLip
        ..strokeWidth = 10,
    );
    // Hazard yellow-black stripe curb
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 8, spanW, 10),
      Paint()..color = AppColors.gold,
    );
  }

  static void _paintDesert(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
  }) {
    canvas.drawCircle(
      const Offset(830, 92),
      34,
      Paint()..color = const Color(0xFFFEF08A),
    );
    // Warm sandstone dunes
    canvas.drawPath(
      Path()
        ..moveTo(minX, WorldMetrics.floorY)
        ..quadraticBezierTo(280, 340, 560, WorldMetrics.floorY)
        ..quadraticBezierTo(790, 355, maxX, WorldMetrics.floorY)
        ..close(),
      Paint()..color = const Color(0xFFFDE68A),
    );
    // Distant saguaro cactus
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(270, 330, 20, 140),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF16A34A),
    );
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 5, spanW, 8),
      Paint()..color = const Color(0xFFEAB308),
    );
  }

  static void _paintCourtyard(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundBase,
    required Color groundAlt,
  }) {
    // Mediterranean stone columns
    for (final cx in [280.0, 560.0, 880.0]) {
      canvas.drawRect(
        Rect.fromLTWH(cx - 16, 120, 32, WorldMetrics.floorY - 120),
        Paint()..color = const Color(0xFFE7E5E4),
      );
    }
    _paintCheckerFloor(
      canvas,
      minX: minX,
      maxX: maxX,
      spanW: spanW,
      altColor: groundAlt,
      baseboardColor: const Color(0xFFD6D3D1),
    );
  }

  static void _paintSnowPeak(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    // Crisp icy peaks
    canvas.drawPath(
      Path()
        ..moveTo(minX, WorldMetrics.floorY)
        ..lineTo(220, 210)
        ..lineTo(440, 380)
        ..lineTo(680, 180)
        ..lineTo(maxX, WorldMetrics.floorY)
        ..close(),
      Paint()..color = const Color(0xFFBAE6FD),
    );
    // Animated falling snowflakes
    final snowPaint = Paint()..color = Colors.white;
    for (var i = 0; i < 24; i++) {
      final sx = (i * 43.0 + math.sin(ambientTime + i) * 16.0) % 1000.0;
      final sy = reducedMotion
          ? (i * 19.0) % WorldMetrics.floorY
          : ((i * 31.0 + ambientTime * 68.0) % WorldMetrics.floorY);
      canvas.drawCircle(Offset(sx, sy), 3.0, snowPaint);
    }
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 5, spanW, 10),
      Paint()..color = const Color(0xFFE0F2FE),
    );
  }

  static void _paintMoonSurface(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Stars & bright blue Earth in space sky!
    final starPaint = Paint()..color = Colors.white;
    for (final s in const [
      Offset(90, 70),
      Offset(210, 140),
      Offset(330, 55),
      Offset(490, 120),
      Offset(660, 80),
      Offset(880, 130),
    ]) {
      canvas.drawCircle(s, 2.0, starPaint);
    }
    // Earth globe
    canvas.drawCircle(
      const Offset(420, 125),
      44,
      Paint()..color = AppColors.azure,
    );
    canvas.drawCircle(
      const Offset(406, 114),
      16,
      Paint()..color = AppColors.mint,
    );
    canvas.drawCircle(
      const Offset(436, 136),
      14,
      Paint()..color = AppColors.mint,
    );
    // Lunar horizon craters
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 4, spanW, 10),
      Paint()..color = const Color(0xFF94A3B8),
    );
  }

  static void _paintRainyAlley(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    // Brick alley pattern & glowing streetlight
    canvas.drawCircle(
      const Offset(260, 115),
      32,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      const Offset(260, 115),
      10,
      Paint()..color = const Color(0xFFFEF08A),
    );
    final rainPaint = Paint()
      ..color = const Color(0xFFBAE6FD).withValues(alpha: 0.45)
      ..strokeWidth = 1.6;
    for (var i = 0; i < 28; i++) {
      final rx = (i * 37.0) % 1000.0;
      final ry = reducedMotion
          ? (i * 23.0) % WorldMetrics.floorY
          : ((i * 41.0 + ambientTime * 340.0) % WorldMetrics.floorY);
      canvas.drawLine(Offset(rx, ry), Offset(rx - 6, ry + 16), rainPaint);
    }
  }

  static void _paintRoyalPalace(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Marble pillars + gold trim + plush red carpet
    for (final cx in [280.0, 560.0, 880.0]) {
      canvas.drawRect(
        Rect.fromLTWH(cx - 18, 40, 36, WorldMetrics.floorY - 40),
        Paint()..color = const Color(0xFFFEF3C7),
      );
      canvas.drawRect(
        Rect.fromLTWH(cx - 22, 40, 44, 16),
        Paint()..color = AppColors.gold,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 12),
      Paint()..color = AppColors.gold,
    );
  }

  static void _paintVolcano(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Distant volcano silhouette & gentle steam plume
    canvas.drawPath(
      Path()
        ..moveTo(220, WorldMetrics.floorY)
        ..lineTo(390, 210)
        ..lineTo(470, 210)
        ..lineTo(640, WorldMetrics.floorY)
        ..close(),
      Paint()..color = const Color(0xFF78716C),
    );
    canvas.drawPath(
      Path()
        ..moveTo(405, 210)
        ..lineTo(455, 210)
        ..lineTo(435, 245)
        ..close(),
      Paint()..color = const Color(0xFFF97316),
    );
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 10),
      Paint()..color = const Color(0xFF57534E),
    );
  }

  static void _paintGolfCourse(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    canvas.drawCircle(
      const Offset(840, 88),
      28,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawPath(
      Path()
        ..moveTo(minX, WorldMetrics.floorY)
        ..quadraticBezierTo(300, 355, 620, WorldMetrics.floorY)
        ..quadraticBezierTo(820, 385, maxX, WorldMetrics.floorY)
        ..close(),
      Paint()..color = const Color(0xFF86EFAC),
    );
    // Sand bunker on mid fairway
    canvas.drawOval(
      const Rect.fromLTWH(440, WorldMetrics.floorY - 10, 120, 22),
      Paint()..color = const Color(0xFFFEF08A),
    );
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 4, spanW, 8),
      Paint()..color = const Color(0xFF22C55E),
    );
  }

  static void _paintPoolParty(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Poolside fence & deck on left
    canvas.drawRect(
      Rect.fromLTWH(minX, 340, spanW, 130),
      Paint()..color = const Color(0xFFE0F2FE),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, WorldMetrics.floorY - 10, 310, 18),
      Paint()..color = const Color(0xFFFDE68A),
    );
    // Turquoise swimming pool water on right!
    canvas.drawRect(
      Rect.fromLTWH(310, WorldMetrics.floorY - 12, maxX - 310, 110),
      Paint()..color = const Color(0xFF0EA5E9),
    );
  }

  static void _paintBasketballCourt(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Chainlink park fence & court lines
    canvas.drawRect(
      Rect.fromLTWH(minX, 240, spanW, 6),
      Paint()..color = const Color(0xFF94A3B8),
    );
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 5, spanW, 8),
      Paint()..color = Colors.white,
    );
  }

  static void _paintAquariumRoom(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required Color groundAlt,
  }) {
    // Bright sunlit gallery wall & window frame
    _paintCheckerFloor(
      canvas,
      minX: minX,
      maxX: maxX,
      spanW: spanW,
      altColor: groundAlt,
      baseboardColor: const Color(0xFFCBD5E1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(230, 85, 190, 120),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFBAE6FD),
    );
  }

  static void _paintSubmarineDeck(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
    required double ambientTime,
    required bool reducedMotion,
  }) {
    final waveY = WorldMetrics.floorY - 30.0;
    canvas.drawRect(
      Rect.fromLTWH(minX, waveY, spanW, 130),
      Paint()..color = const Color(0xFF0284C7),
    );
    // Steel submarine hull deck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(40, WorldMetrics.floorY - 16, 840, 36),
        const Radius.circular(18),
      ),
      Paint()..color = const Color(0xFF475569),
    );
    // Conning tower on left
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(230, 320, 75, 140),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF64748B),
    );
  }

  static void _paintTreehouse(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Big oak trunk & lush canopy leaves
    canvas.drawRect(
      const Rect.fromLTWH(80, 120, 56, WorldMetrics.floorY - 120),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(70, 405, 150, 16),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFB45309),
    );
    for (final c in const [Offset(110, 120), Offset(210, 110), Offset(310, 130)]) {
      canvas.drawCircle(c, 58, Paint()..color = const Color(0xFF22C55E));
    }
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 10),
      Paint()..color = const Color(0xFF4ADE80),
    );
  }

  static void _paintStadium(
    Canvas canvas, {
    required double minX,
    required double maxX,
    required double spanW,
  }) {
    // Bright stadium floodlights & tiered stands
    canvas.drawRect(
      Rect.fromLTWH(minX, 270, spanW, WorldMetrics.floorY - 270),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    for (final lx in [210.0, 790.0]) {
      canvas.drawRect(
        Rect.fromLTWH(lx - 26, 65, 52, 24),
        Paint()..color = const Color(0xFFFDE047),
      );
      canvas.drawRect(
        Rect.fromLTWH(lx - 4, 89, 8, 181),
        Paint()..color = const Color(0xFF64748B),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(minX, WorldMetrics.floorY - 6, spanW, 10),
      Paint()..color = const Color(0xFF16A34A),
    );
  }
}
