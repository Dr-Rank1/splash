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
    this.equippedHat = CharacterHat.stageDefault,
    this.equippedPet = CompanionPet.none,
    this.streamStyle = StreamStyle.classic,
    this.ghostArc,
  });

  final PhysicsEngine engine;
  final RoomThemePalette palette;
  final double ambientTime;
  final bool showTrajectoryHint;
  final bool reducedMotion;
  final bool isDraggingAim;
  final double cameraShake;
  final CharacterHat equippedHat;
  final CompanionPet equippedPet;
  final StreamStyle streamStyle;
  final List<List<double>>? ghostArc;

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
    _paintBumpers(canvas);
    _paintCoinRings(canvas);
    _paintWaterwheel(canvas);
    _paintGhostArc(canvas);
    _paintDecals(canvas);
    if (engine.stealthMode) {
      _paintStealthSleeper(canvas);
    }
    TargetRenderer.paintTarget(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
    );
    _paintMovingBlocker(canvas);
    CharacterRenderer.paintCharacter(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
      equippedHat: equippedHat,
      equippedPet: equippedPet,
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

      // Scene-specific wind-carried leaf/snowflake/dust speck
      if (!reducedMotion) {
        final particleColor = engine.level.scene == LevelScene.snow
            ? Colors.white
            : (engine.level.scene == LevelScene.park ||
                    engine.level.scene == LevelScene.forestPond
                ? const Color(0xFF22C55E)
                : AppColors.gold);
        canvas.save();
        canvas.translate(endX - dir * 24, baseY + math.sin(ambientTime * 4 + i) * 6);
        canvas.rotate(ambientTime * 3 + i);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 7, height: 4),
          Paint()..color = particleColor.withValues(alpha: 0.72),
        );
        canvas.restore();
      }
    }
  }

  void _paintGhostArc(Canvas canvas) {
    final pts = ghostArc;
    if (pts == null || pts.length < 2) return;
    final p = Paint()..color = AppColors.inkMuted.withValues(alpha: 0.36);
    for (final pt in pts) {
      if (pt.length >= 2) {
        canvas.drawCircle(Offset(pt[0], pt[1]), 2.6, p);
      }
    }
  }

  void _paintBumpers(Canvas canvas) {
    for (var i = 0; i < engine.level.bumpers.length; i++) {
      final b = engine.level.bumpers[i];
      final pulse = reducedMotion ? 0.0 : (engine.bumperPulses[i] ?? 0.0);
      final r = b.radius * (1.0 + pulse * 0.16);
      canvas.drawCircle(
        b.center + const Offset(2, 4),
        r,
        Paint()..color = Colors.black.withValues(alpha: 0.14),
      );
      canvas.drawCircle(b.center, r, Paint()..color = AppColors.coral);
      canvas.drawCircle(b.center, r * 0.65, Paint()..color = AppColors.gold);
      canvas.drawCircle(b.center, r * 0.28, Paint()..color = Colors.white);
      if (pulse > 0.05) {
        canvas.drawCircle(
          b.center,
          r + (1.0 - pulse) * 18.0,
          Paint()
            ..color = AppColors.gold.withValues(alpha: pulse * 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
  }

  void _paintCoinRings(Canvas canvas) {
    for (var i = 0; i < engine.level.coinRings.length; i++) {
      if (engine.collectedCoinRings.contains(i)) continue;
      final ring = engine.level.coinRings[i];
      final bob = reducedMotion ? 0.0 : math.sin(ambientTime * 4.2 + i) * 5.0;
      final c = ring.center + Offset(0, bob);
      canvas.drawCircle(
        c,
        ring.radius,
        Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.0,
      );
      canvas.drawCircle(
        c,
        ring.radius - 6,
        Paint()..color = AppColors.gold.withValues(alpha: 0.16),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '+${ring.coins}',
          style: const TextStyle(
            color: AppColors.goldLip,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(c.dx - tp.width * 0.5, c.dy - tp.height * 0.5));
    }
  }

  void _paintWaterwheel(Canvas canvas) {
    final wheel = engine.level.waterwheel;
    if (wheel == null) return;
    final c = wheel.center;
    final r = wheel.radius;
    final prog = engine.wheelProgress;

    canvas.drawCircle(c, r + 7, Paint()..color = AppColors.surface.withValues(alpha: 0.75));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r + 7),
      -math.pi * 0.5,
      math.pi * 2.0 * prog,
      false,
      Paint()
        ..color = prog >= 1.0 ? AppColors.mint : AppColors.azure
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(engine.wheelAngle);
    final spokePaint = Paint()
      ..color = const Color(0xFFB45309)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3.0;
      canvas.drawLine(
        Offset.zero,
        Offset(math.cos(a) * r, math.sin(a) * r),
        spokePaint,
      );
      canvas.drawCircle(
        Offset(math.cos(a) * (r - 2), math.sin(a) * (r - 2)),
        5.5,
        Paint()..color = AppColors.gold,
      );
    }
    canvas.drawCircle(Offset.zero, 9, Paint()..color = AppColors.ink);
    canvas.restore();
  }

  void _paintMovingBlocker(Canvas canvas) {
    final blocker = engine.level.movingBlocker;
    final pos = engine.currentBlockerCenter;
    if (blocker == null || pos == null) return;

    if (blocker.kind == 'cat') {
      // Cute grey alley cat patrolling!
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: blocker.width * 0.78, height: 22),
        Paint()..color = const Color(0xFF475569),
      );
      canvas.drawCircle(pos + const Offset(16, -8), 11, Paint()..color = const Color(0xFF475569));
      canvas.drawPath(
        Path()
          ..moveTo(pos.dx + 10, pos.dy - 17)
          ..lineTo(pos.dx + 14, pos.dy - 26)
          ..lineTo(pos.dx + 18, pos.dy - 17)
          ..close(),
        Paint()..color = const Color(0xFF475569),
      );
      canvas.drawCircle(pos + const Offset(19, -9), 2.2, Paint()..color = AppColors.gold);
      final tail = reducedMotion ? 0.0 : math.sin(ambientTime * 8.0) * 6.0;
      canvas.drawLine(
        pos + const Offset(-18, 0),
        pos + Offset(-28, -14 + tail),
        Paint()
          ..color = const Color(0xFF475569)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    } else {
      // Swooping seagull!
      final flap = reducedMotion ? 0.0 : math.sin(ambientTime * 11.0) * 9.0;
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: 34, height: 14),
        Paint()..color = Colors.white,
      );
      canvas.drawPath(
        Path()
          ..moveTo(pos.dx - 16, pos.dy)
          ..quadraticBezierTo(pos.dx, pos.dy - 18 + flap, pos.dx + 16, pos.dy),
        Paint()
          ..color = const Color(0xFFCBD5E1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(pos + const Offset(16, -2), 7, Paint()..color = Colors.white);
      canvas.drawOval(
        Rect.fromCenter(center: pos + const Offset(23, -1), width: 9, height: 4),
        Paint()..color = AppColors.gold,
      );
    }
  }

  void _paintStealthSleeper(Canvas canvas) {
    final anchor = const Offset(895, 195);
    final woke = engine.failReason == FailReason.wokeSleeper;
    // Cozy cloud/bed corner indicator with sleeping buddy
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: anchor, width: 82, height: 48),
        const Radius.circular(18),
      ),
      Paint()..color = woke ? AppColors.coral : AppColors.surface.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      anchor + const Offset(-14, -4),
      13,
      Paint()..color = const Color(0xFFF5C6A5),
    );
    final label = woke
        ? 'HEY!'
        : (engine.noiseLevel > 0.6 ? '!?' : 'Zzz');
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: woke ? Colors.white : (engine.noiseLevel > 0.6 ? AppColors.coral : AppColors.violet),
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(anchor.dx + 2, anchor.dy - tp.height * 0.5));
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

    final (edgeColor, coreColor) = _streamColors(0);

    if (engine.currentPhysics.spread < 0.48 && streamStyle != StreamStyle.rainbowPrism) {
      final ribbonPaint = Paint()
        ..color = edgeColor.withValues(alpha: 0.78)
        ..strokeWidth = 6.2
        ..strokeCap = StrokeCap.round;
      final corePaint = Paint()
        ..color = coreColor.withValues(alpha: 0.95)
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

    for (var i = 0; i < pts.length; i++) {
      final p = pts[i];
      final colors = _streamColors(p.seq);
      final bloomPaint = Paint()..color = colors.$2.withValues(alpha: 0.28);
      final outerDrop = Paint()..color = colors.$1;
      final innerDrop = Paint()..color = colors.$2;

      final speed = math.sqrt(p.vx * p.vx + p.vy * p.vy);
      final stretch = (1.0 + (speed / 700.0) * 0.75).clamp(1.0, 1.85);
      final angle = math.atan2(p.vy, p.vx);

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(angle);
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
      if (streamStyle == StreamStyle.sparklingSoda ||
          streamStyle == StreamStyle.goldenChampagne ||
          streamStyle == StreamStyle.stardust) {
        if (i.isEven) {
          canvas.drawCircle(
            Offset(-p.radius * 0.7, -p.radius * 0.6),
            1.6,
            Paint()..color = Colors.white.withValues(alpha: 0.9),
          );
        }
      }
      canvas.restore();
    }
  }

  (Color edge, Color core) _streamColors(int seq) {
    return switch (streamStyle) {
      StreamStyle.classic => (AppColors.streamEdge, AppColors.streamCore),
      StreamStyle.sparklingSoda => (const Color(0xFF0EA5E9), const Color(0xFFE0F2FE)),
      StreamStyle.frostSlush => (const Color(0xFF0284C7), const Color(0xFFBAE6FD)),
      StreamStyle.stardust => (AppColors.violet, const Color(0xFFFDE047)),
      StreamStyle.goldenChampagne => (const Color(0xFFD97706), const Color(0xFFFEF08A)),
      StreamStyle.rainbowPrism => (
          HSLColor.fromAHSL(1.0, (seq * 22.0) % 360.0, 0.85, 0.58).toColor(),
          HSLColor.fromAHSL(1.0, (seq * 22.0) % 360.0, 0.90, 0.82).toColor(),
        ),
    };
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
