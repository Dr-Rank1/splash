import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'character_renderer.dart';
import 'scene_backdrops.dart';
import 'target_renderer.dart';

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

/// Orchestrates the 16 distinct world scenes, targets, outfits, wind, stream, and callouts.
class BathroomPainter extends CustomPainter {
  BathroomPainter({
    required this.engine,
    required this.palette,
    required this.ambientTime,
    required this.showTrajectoryHint,
    required this.reducedMotion,
    this.isDraggingAim = false,
    this.cameraShake = 0.0,
  });

  final PhysicsEngine engine;
  final RoomThemePalette palette;
  final double ambientTime;
  final bool showTrajectoryHint;
  final bool reducedMotion;
  final bool isDraggingAim;
  final double cameraShake;

  @override
  void paint(Canvas canvas, Size size) {
    final worldRect = WorldViewport.computeWorldRect(size);
    final scale = worldRect.width / WorldMetrics.width;
    final floorScreenY = worldRect.top + WorldMetrics.floorY * scale;

    final edge = SceneBackdropRenderer.edgeColorsFor(
      engine.level.scene,
      palette,
    );

    final fullSkyRect = Rect.fromLTWH(0, 0, size.width, floorScreenY);
    canvas.drawRect(
      fullSkyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [edge.$1, edge.$2],
        ).createShader(fullSkyRect),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, floorScreenY, size.width, size.height - floorScreenY),
      Paint()..color = edge.$3,
    );

    final shakeX = (!reducedMotion && cameraShake > 0.05)
        ? math.sin(ambientTime * 62.0) * cameraShake
        : 0.0;
    final shakeY = (!reducedMotion && cameraShake > 0.05)
        ? math.cos(ambientTime * 48.0) * cameraShake * 0.7
        : 0.0;

    canvas.save();
    canvas.translate(worldRect.left + shakeX, worldRect.top + shakeY);
    canvas.scale(scale, scale);

    final minX = -worldRect.left / scale;
    final maxX = minX + (worldRect.width + worldRect.left * 2) / scale;

    SceneBackdropRenderer.paintBackdrop(
      canvas,
      scene: engine.level.scene,
      palette: palette,
      minX: minX,
      maxX: maxX,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
    );
    _paintWindRibbons(canvas);
    _paintTrackIfSliding(canvas);
    _paintDeflectorsAndCurtains(canvas);
    _paintDecals(canvas);
    TargetRenderer.paintTarget(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
    );
    CharacterRenderer.paintCharacter(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
    );
    _paintAimGizmo(canvas);
    _paintStreamAndParticles(canvas);
    _paintAmbientMotes(canvas);
    _paintBursts(canvas);
    _paintCallouts(canvas);

    canvas.restore();
  }

  void _paintAmbientMotes(Canvas canvas) {
    if (reducedMotion) return;
    final scene = engine.level.scene;
    final isSpark = scene == LevelScene.campfire || scene == LevelScene.volcano;
    final isSteam = scene == LevelScene.volcano ||
        scene == LevelScene.bathroom ||
        scene == LevelScene.kitchen;
    final isStars = scene == LevelScene.moon || scene == LevelScene.palace;
    if (!isSpark && !isSteam && !isStars) return;

    final color = isSpark
        ? const Color(0xFFF97316)
        : (isStars ? const Color(0xFFFDE047) : Colors.white);
    for (var i = 0; i < 8; i++) {
      final mx = 120.0 + (i * 112.0 + math.sin(ambientTime * 0.9 + i) * 18.0);
      final rise = (ambientTime * (isSpark ? 38.0 : 22.0) + i * 55.0) % 240.0;
      final my = WorldMetrics.floorY - 30.0 - rise;
      final alpha = (1.0 - rise / 240.0) * 0.48;
      canvas.drawCircle(
        Offset(mx, my),
        isSteam ? 3.5 : 2.2,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  void _paintWindRibbons(Canvas canvas) {
    final draft = engine.currentPhysics.draft;
    if (draft.abs() < 0.08) return;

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
          text: const TextSpan(
            text: 'BANK MIRROR',
            style: TextStyle(
              color: AppColors.ink,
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
            canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), ribbonPaint);
            canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), corePaint);
          }
        }
      }
    }

    final bloomPaint = Paint()
      ..color = AppColors.streamCore.withValues(alpha: 0.28);
    final outerDrop = Paint()..color = AppColors.streamEdge;
    final innerDrop = Paint()..color = AppColors.streamCore;
    for (final p in pts) {
      final speed = math.sqrt(p.vx * p.vx + p.vy * p.vy);
      final stretch = (1.0 + (speed / 700.0) * 0.75).clamp(1.0, 1.85);
      final angle = math.atan2(p.vy, p.vx);

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(angle);
      // Soft metaball-style fluid bloom + velocity-stretched liquid teardrop
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.radius * 2.5 * stretch,
          height: p.radius * 2.3,
        ),
        bloomPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.radius * 2.0 * stretch,
          height: p.radius * 1.85,
        ),
        outerDrop,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.radius * 1.15 * stretch,
          height: p.radius * 1.0,
        ),
        innerDrop,
      );
      canvas.restore();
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
