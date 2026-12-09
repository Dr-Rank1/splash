import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../engine/physics_engine.dart';
import '../engine/rigid_prop_world.dart';
import '../feel/character_mood.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../services/quality_service.dart';
import 'backdrop_cache.dart';
import 'character_renderer.dart';
import 'gadget_renderer.dart';
import 'scene_atmosphere.dart';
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
    // Stable aim angle/origin so the knob tracks the player's intent, not sway.
    final origin = engine.aimNozzleOrigin;
    final rad = engine.aimAngleDeg * math.pi / 180.0;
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
    this.cameraPunch = 1.0,
    this.winPushIn = 0.0,
    this.streamBoost = 0.0,
    this.characterMood = CharacterMood.calm,
    this.equippedHat = CharacterHat.stageDefault,
    this.equippedPet = CompanionPet.none,
    this.streamStyle = StreamStyle.classic,
    this.customStreamColor,
    this.ghostArc,
    this.raceGhostEngine,
    this.hintArc,
    this.slingshotPullPoint,
    this.streamPalette,
    this.realClockSky = false,
    this.streamShader,
    this.rippleShader,
    this.backdropCache,
    this.quality,
    this.resolveCallout,
    this.painterLabels,
    Listenable? repaint,
  })  : _repaintListenable = repaint,
        super(repaint: repaint);

  final PhysicsEngine engine;
  final RoomThemePalette palette;
  final double ambientTime;
  final bool showTrajectoryHint;
  final bool reducedMotion;
  final bool isDraggingAim;
  final double cameraShake;
  final double cameraPunch;
  final double winPushIn;
  final double streamBoost;
  final CharacterMood characterMood;
  final CharacterHat equippedHat;
  final CompanionPet equippedPet;
  final StreamStyle streamStyle;
  final Color? customStreamColor;
  final List<List<double>>? ghostArc;
  final PhysicsEngine? raceGhostEngine;

  /// Temporary paid-hint arc (world points).
  final List<Offset>? hintArc;

  /// Finger pull point while slingshot aiming (world space).
  final Offset? slingshotPullPoint;

  /// Optional color-blind remapping for stream core/edge.
  final ColorModePalette? streamPalette;
  final bool realClockSky;
  final ui.FragmentShader? streamShader;
  final ui.FragmentShader? rippleShader;
  final BackdropCache? backdropCache;
  final QualityService? quality;
  final String Function(CalloutId id, {int? count})? resolveCallout;
  final Map<String, String>? painterLabels;
  final Listenable? _repaintListenable;

  String _painterLabel(String key, String fallback) =>
      painterLabels?[key] ?? fallback;

  // Reused paints to avoid per-frame allocations in hot paths.
  final Paint _fillPaint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final worldRect = WorldViewport.computeWorldRect(size);
    final scale = worldRect.width / WorldMetrics.width;
    final floorScreenY = worldRect.top + WorldMetrics.floorY * scale;

    // Extend past letterbox so 20:9+ devices keep filled sides (no flat bars).
    final rawMinX = -worldRect.left / scale;
    final rawMaxX = rawMinX + (worldRect.width + worldRect.left * 2) / scale;
    final minX = SceneAtmosphere.paddedMinX(rawMinX);
    final maxX = SceneAtmosphere.paddedMaxX(rawMaxX);
    final atmosphere = quality == null || quality!.allows(Fx.sceneAtmosphere);
    final shadowsOn = quality == null || quality!.allows(Fx.contactShadows);
    final targetPolish = quality == null || quality!.allows(Fx.targetPolish);
    final charPolish = quality == null || quality!.allows(Fx.characterPolish);

    final cache = backdropCache;
    if (cache != null) {
      cache.paintCached(
        canvas: canvas,
        size: size,
        worldRect: worldRect,
        scene: engine.level.scene,
        palette: palette,
        realClockSky: realClockSky,
        minX: minX,
        maxX: maxX,
        floorScreenY: floorScreenY,
      );
    } else {
      final edge = SceneBackdropRenderer.edgeColorsFor(
        engine.level.scene,
        palette,
      );
      // Full-bleed sky/ground across the entire canvas (ultra-wide safe).
      final fullSkyRect = Rect.fromLTWH(0, 0, size.width, floorScreenY);
      canvas.drawRect(
        fullSkyRect,
        _fillPaint
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [edge.$1, edge.$2],
          ).createShader(fullSkyRect),
      );
      _fillPaint.shader = null;
      canvas.drawRect(
        Rect.fromLTWH(0, floorScreenY, size.width, size.height - floorScreenY),
        _fillPaint..color = edge.$3,
      );
    }

    final shakeAmt = (!reducedMotion && cameraShake > 0.05) ? cameraShake : 0.0;
    // Soft falloff envelope so peaks don't feel harsh.
    final shakeEnv = shakeAmt <= 0
        ? 0.0
        : shakeAmt * (0.55 + 0.45 * math.sin(ambientTime * 9.0).abs());
    final shakeX = shakeEnv > 0.05
        ? math.sin(ambientTime * 58.0) * shakeEnv
        : 0.0;
    final shakeY = shakeEnv > 0.05
        ? math.cos(ambientTime * 46.0) * shakeEnv * 0.72
        : 0.0;

    final punch = reducedMotion ? 1.0 : cameraPunch.clamp(0.96, 1.06);
    final push = reducedMotion ? 0.0 : winPushIn.clamp(0.0, 1.0);
    final punchScale = punch * (1.0 + push * 0.045);
    final cx = worldRect.center.dx;
    final cy = worldRect.center.dy;
    // Ease camera toward the bowl during win slow-mo.
    final targetScreenX =
        worldRect.left + engine.currentToiletX * scale;
    final targetScreenY =
        worldRect.top + engine.currentBowlRimY * scale;
    final pushX = (targetScreenX - cx) * push * 0.18;
    final pushY = (targetScreenY - cy) * push * 0.14;

    canvas.save();
    canvas.translate(cx + shakeX + pushX, cy + shakeY + pushY);
    canvas.scale(punchScale, punchScale);
    canvas.translate(-cx, -cy);
    canvas.translate(worldRect.left, worldRect.top);
    canvas.scale(scale, scale);

    if (cache == null) {
      SceneBackdropRenderer.paintBackdrop(
        canvas,
        scene: engine.level.scene,
        palette: palette,
        minX: minX,
        maxX: maxX,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
      );
    }
    if (atmosphere) {
      final edge = SceneBackdropRenderer.edgeColorsFor(
        engine.level.scene,
        palette,
      );
      SceneAtmosphere.paintParallaxLayers(
        canvas,
        scene: engine.level.scene,
        minX: minX,
        maxX: maxX,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
        farTint: edge.$1,
        midTint: edge.$4,
      );
      final night = engine.level.scene == LevelScene.campfire ||
          engine.level.scene == LevelScene.moon ||
          engine.level.scene == LevelScene.alley;
      SceneAtmosphere.paintLightRays(
        canvas,
        minX: minX,
        maxX: maxX,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
        night: night,
      );
      SceneAtmosphere.paintAmbientCritters(
        canvas,
        scene: engine.level.scene,
        minX: minX,
        maxX: maxX,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
      );
    }
    if (realClockSky) {
      _paintRealClockSkyTint(canvas, minX, maxX);
    }
    _paintWindRibbons(canvas);
    _paintTrackIfSliding(canvas);
    _paintAirVents(canvas);
    _paintGravityOrbs(canvas);
    _paintDeflectorsAndCurtains(canvas);
    _paintIceBlocks(canvas);
    _paintSpongePad(canvas);
    _paintWindVane(canvas);
    _paintBumpers(canvas);
    _paintCoinRings(canvas);
    _paintPortals(canvas);
    _paintWaterwheel(canvas);
    GadgetRenderer.paintAll(
      canvas,
      engine: engine,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
    );
    final q = quality;
    if (q == null || q.allows(Fx.ghostArc)) {
      _paintGhostArc(canvas);
    }
    _paintDecals(canvas);
    if (engine.stealthMode) {
      _paintStealthSleeper(canvas);
    }
    if (engine.level.isCarouselBoss) {
      _paintCarouselDecoys(canvas);
    }
    if (shadowsOn) {
      SceneAtmosphere.paintContactShadow(
        canvas,
        center: Offset(engine.currentToiletX + 8, WorldMetrics.floorY + 4),
        width: engine.level.bowlHalfWidth * 2.6 + 36,
        height: 16,
        alpha: 0.14,
      );
      SceneAtmosphere.paintContactShadow(
        canvas,
        center: Offset(engine.characterFootPosition.dx, WorldMetrics.floorY + 4),
        width: 72,
        height: 12,
        alpha: 0.15,
      );
    }
    TargetRenderer.paintTarget(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
      polish: targetPolish,
      tapToLiftLabel: _painterLabel('tapToLift', 'TAP TO LIFT!'),
    );
    if (engine.level.isSensorBoss) {
      _paintSensorEye(canvas);
    }
    _paintSoapBubbles(canvas);
    _paintMovingBlocker(canvas);
    _paintRigidProps(canvas);
    final raceGhost = raceGhostEngine;
    final paintRaceGhost = raceGhost != null &&
        (q == null || q.allows(Fx.raceGhost));
    if (paintRaceGhost) {
      _paintRaceGhostStream(canvas, raceGhost);
      CharacterRenderer.paintCharacter(
        canvas,
        engine: raceGhost,
        palette: palette,
        ambientTime: ambientTime,
        reducedMotion: reducedMotion,
        equippedHat: equippedHat,
        equippedPet: equippedPet,
        mood: characterMood,
        polish: charPolish,
        appearanceAlpha: 0.35,
        outlineOnly: true,
      );
    }
    CharacterRenderer.paintCharacter(
      canvas,
      engine: engine,
      palette: palette,
      ambientTime: ambientTime,
      reducedMotion: reducedMotion,
      equippedHat: equippedHat,
      equippedPet: equippedPet,
      mood: characterMood,
      polish: charPolish,
    );
    if (engine.splitDuelMode) {
      _paintSplitDuelP2Character(canvas);
    }
    _paintAimGizmo(canvas);
    final allowShader = streamShader != null &&
        streamStyle != StreamStyle.rainbowPrism &&
        (q == null || q.allows(Fx.streamShader));
    if (!allowShader) {
      _paintStreamAndParticles(canvas);
    }
    if (q == null || q.effective != GraphicsQuality.low) {
      _paintAmbientMotes(canvas);
    }
    _paintBursts(canvas);
    _paintCallouts(canvas);
    if (engine.activeModifiers.contains(ChallengeModifier.foggyMirror) &&
        !engine.isWon &&
        (q == null || q.allows(Fx.fog))) {
      _paintFogModifier(canvas);
    }

    canvas.restore();

    if (allowShader) {
      _paintShaderStream(canvas, size, worldRect);
    }
    if (rippleShader != null && engine.ripples.isNotEmpty) {
      _paintShaderRipples(canvas, size, worldRect);
    }
    if (atmosphere) {
      SceneAtmosphere.paintVignette(canvas, size);
    }
  }

  void _paintRigidProps(Canvas canvas) {
    final List<RigidPropSnapshot> props = engine.rigidProps;
    if (props.isEmpty) return;

    for (final prop in props) {
      canvas.save();
      canvas.translate(prop.center.dx, prop.center.dy);
      canvas.rotate(prop.angleRad);

      switch (prop.kind) {
        case PhysicsPropKind.rubberDuck:
          final r = prop.radius;
          // Duck body + head + wing + orange beak
          canvas.drawOval(
            Rect.fromCenter(center: Offset(0, r * 0.2), width: r * 1.9, height: r * 1.25),
            Paint()..color = const Color(0xFFFACC15),
          );
          canvas.drawCircle(
            Offset(r * 0.42, -r * 0.42),
            r * 0.56,
            Paint()..color = const Color(0xFFFDE047),
          );
          canvas.drawPath(
            Path()
              ..moveTo(r * 0.9, -r * 0.46)
              ..lineTo(r * 1.32, -r * 0.34)
              ..lineTo(r * 0.88, -r * 0.22)
              ..close(),
            Paint()..color = const Color(0xFFF97316),
          );
          canvas.drawCircle(
            Offset(r * 0.56, -r * 0.52),
            2.2,
            Paint()..color = AppColors.ink,
          );
        case PhysicsPropKind.cup:
          final hw = prop.halfWidth;
          final hh = prop.halfHeight;
          final path = Path()
            ..moveTo(-hw * 0.96, -hh)
            ..lineTo(hw * 0.96, -hh)
            ..lineTo(hw * 0.72, hh)
            ..lineTo(-hw * 0.72, hh)
            ..close();
          canvas.drawPath(
            path,
            Paint()..color = const Color(0xFFEF4444),
          );
          canvas.drawRect(
            Rect.fromLTWH(-hw, -hh - 2, hw * 2, 4),
            Paint()..color = Colors.white,
          );
          canvas.drawRect(
            Rect.fromLTWH(-hw * 0.72, -hh * 0.2, hw * 1.44, 4),
            Paint()..color = Colors.white.withValues(alpha: 0.75),
          );
        case PhysicsPropKind.beachBall:
          final r = prop.radius;
          canvas.drawCircle(
            Offset.zero,
            r,
            Paint()..color = Colors.white,
          );
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: r),
            0,
            math.pi * 0.65,
            true,
            Paint()..color = AppColors.coral,
          );
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: r),
            math.pi * 1.05,
            math.pi * 0.65,
            true,
            Paint()..color = AppColors.azure,
          );
          canvas.drawCircle(
            Offset.zero,
            r * 0.28,
            Paint()..color = AppColors.gold,
          );
          canvas.drawCircle(
            Offset.zero,
            r,
            Paint()
              ..color = AppColors.ink.withValues(alpha: 0.16)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        case PhysicsPropKind.seesaw:
          final hw = prop.halfWidth;
          final hh = prop.halfHeight;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: hw * 2, height: hh * 2),
              Radius.circular(hh),
            ),
            Paint()..color = const Color(0xFFF59E0B),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(0, -hh * 0.25), width: hw * 1.92, height: hh * 0.7),
              Radius.circular(hh * 0.4),
            ),
            Paint()..color = const Color(0xFFFDE68A),
          );
          canvas.drawCircle(
            Offset.zero,
            5.0,
            Paint()..color = AppColors.ink,
          );
      }

      canvas.restore();
    }
  }

  void _paintShaderStream(Canvas canvas, Size size, Rect worldRect) {
    final pts = engine.particles;
    if (pts.isEmpty) return;
    final shader = streamShader!;
    final scale = worldRect.width / WorldMetrics.width;

    void renderOwner(int owner, Color edgeColor, Color coreColor) {
      final segs = <(double, double, double, double)>[];
      final ownerPts = [
        for (final p in pts)
          if (p.owner == owner) p,
      ];
      if (ownerPts.isEmpty) return;

      final maxSegs = (quality?.streamShaderSegments() ?? 28).clamp(1, 28);
      final step = ownerPts.length <= maxSegs
          ? 1
          : ((ownerPts.length - 1) / (maxSegs - 1)).ceil().clamp(1, 4);
      for (var i = 0; i < ownerPts.length && segs.length < maxSegs; i += step) {
        final cur = ownerPts[i];
        final prevIdx = i - step;
        if (prevIdx >= 0) {
          final prev = ownerPts[prevIdx];
          final distSq = (cur.x - prev.x) * (cur.x - prev.x) +
              (cur.y - prev.y) * (cur.y - prev.y);
          if (cur.emissionId == prev.emissionId &&
              (cur.seq - prev.seq).abs() <= step * 2 + 1 &&
              distSq < 3600.0 * step) {
            segs.add((prev.x, prev.y, cur.x, cur.y));
            continue;
          }
        }
        final tailX = cur.x - cur.vx * 0.016;
        final tailY = cur.y - cur.vy * 0.016;
        segs.add((tailX, tailY, cur.x, cur.y));
      }
      if (segs.isEmpty) return;

      var idx = 0;
      // uSize (vec2)
      shader.setFloat(idx++, size.width);
      shader.setFloat(idx++, size.height);
      // uWorldRect (vec4)
      shader.setFloat(idx++, worldRect.left);
      shader.setFloat(idx++, worldRect.top);
      shader.setFloat(idx++, worldRect.width);
      shader.setFloat(idx++, worldRect.height);
      // uTime, uCount, uThickness
      shader.setFloat(idx++, ambientTime);
      shader.setFloat(idx++, segs.length.toDouble());
      shader.setFloat(idx++, 4.2 + (scale > 0 ? 0.0 : 0.0));
      // uEdgeColor (vec4)
      shader.setFloat(idx++, edgeColor.r);
      shader.setFloat(idx++, edgeColor.g);
      shader.setFloat(idx++, edgeColor.b);
      shader.setFloat(idx++, edgeColor.a);
      // uCoreColor (vec4)
      shader.setFloat(idx++, coreColor.r);
      shader.setFloat(idx++, coreColor.g);
      shader.setFloat(idx++, coreColor.b);
      shader.setFloat(idx++, coreColor.a);
      // uSegs[28] (vec4 * 28 = 112 floats)
      for (var i = 0; i < 28; i++) {
        if (i < segs.length) {
          final s = segs[i];
          shader.setFloat(idx++, s.$1);
          shader.setFloat(idx++, s.$2);
          shader.setFloat(idx++, s.$3);
          shader.setFloat(idx++, s.$4);
        } else {
          shader.setFloat(idx++, -9999.0);
          shader.setFloat(idx++, -9999.0);
          shader.setFloat(idx++, -9999.0);
          shader.setFloat(idx++, -9999.0);
        }
      }

      canvas.drawRect(
        Offset.zero & size,
        Paint()..shader = shader,
      );
    }

    final (edge, core) = _streamColors(0);
    renderOwner(1, edge, core);
    if (engine.splitDuelMode) {
      renderOwner(2, AppColors.violetLip, AppColors.violet);
    }
  }

  void _paintShaderRipples(Canvas canvas, Size size, Rect worldRect) {
    final shader = rippleShader;
    if (shader == null) return;
    final scale = worldRect.width / WorldMetrics.width;

    for (final rip in engine.ripples) {
      final rx = engine.currentToiletX + rip.xOffset;
      final ry = engine.currentBowlRimY + 6.0;
      final ox = worldRect.left + rx * scale;
      final oy = worldRect.top + ry * scale;
      final progress = rip.progress.clamp(0.0, 1.0);
      final col = rip.isBullseye ? AppColors.gold : AppColors.waterCyan;
      final rad = 52.0 * scale;

      var idx = 0;
      shader.setFloat(idx++, size.width);
      shader.setFloat(idx++, size.height);
      shader.setFloat(idx++, ox);
      shader.setFloat(idx++, oy);
      shader.setFloat(idx++, rad);
      shader.setFloat(idx++, progress);
      shader.setFloat(idx++, col.r);
      shader.setFloat(idx++, col.g);
      shader.setFloat(idx++, col.b);
      shader.setFloat(idx++, 0.65);

      canvas.drawCircle(
        Offset(ox, oy),
        rad * (progress + 0.12),
        Paint()..shader = shader,
      );
    }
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
    final draft = engine.draftInverted
        ? -engine.currentPhysics.draft
        : engine.currentPhysics.draft;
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

  void _paintRealClockSkyTint(Canvas canvas, double minX, double maxX) {
    final hour = DateTime.now().hour;
    Color? tint;
    if (hour >= 5 && hour <= 8) {
      tint = const Color(0xFFFED7AA).withValues(alpha: 0.16);
    } else if (hour >= 17 && hour <= 19) {
      tint = const Color(0xFFFDA4AF).withValues(alpha: 0.16);
    } else if (hour >= 20 || hour <= 4) {
      tint = const Color(0xFF818CF8).withValues(alpha: 0.14);
    }
    if (tint != null) {
      canvas.drawRect(
        Rect.fromLTRB(minX, -40, maxX, WorldMetrics.floorY),
        Paint()..color = tint,
      );
    }
  }

  void _paintAirVents(Canvas canvas) {
    for (final vent in engine.level.airVents) {
      final c = vent.center;
      canvas.drawCircle(
        c,
        vent.radius,
        Paint()..color = AppColors.azure.withValues(alpha: 0.09),
      );
      canvas.drawCircle(
        c,
        vent.radius,
        Paint()
          ..color = AppColors.azure.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      // Fan grille
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c + Offset(0, vent.radius * 0.55), width: 46, height: 14),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF475569),
      );
      if (!reducedMotion) {
        for (var i = 0; i < 3; i++) {
          final rise = (ambientTime * 90 + i * 32) % (vent.radius * 1.4);
          canvas.drawLine(
            Offset(c.dx - 16 + i * 16, c.dy + vent.radius * 0.45 - rise),
            Offset(c.dx - 16 + i * 16, c.dy + vent.radius * 0.45 - rise - 16),
            Paint()
              ..color = AppColors.waterCyan.withValues(alpha: 0.65)
              ..strokeWidth = 2.5
              ..strokeCap = StrokeCap.round,
          );
        }
      }
    }
  }

  void _paintGravityOrbs(Canvas canvas) {
    for (final orb in engine.level.gravityOrbs) {
      final pulse = reducedMotion ? 0.0 : math.sin(ambientTime * 4.5) * 6.0;
      canvas.drawCircle(
        orb.center,
        orb.radius + pulse,
        Paint()..color = AppColors.violet.withValues(alpha: 0.08),
      );
      canvas.drawCircle(
        orb.center,
        orb.radius * 0.55,
        Paint()
          ..color = AppColors.violet.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawCircle(orb.center, 18, Paint()..color = AppColors.violet);
      canvas.drawCircle(orb.center, 8, Paint()..color = const Color(0xFFE0E7FF));
    }
  }

  void _paintIceBlocks(Canvas canvas) {
    for (var i = 0; i < engine.level.iceBlocks.length; i++) {
      final block = engine.level.iceBlocks[i];
      final hp = engine.iceBlockHp[i] ?? 0;
      if (hp <= 0) continue;
      final frac = (hp / block.maxHp).clamp(0.15, 1.0);
      final r = RRect.fromRectAndRadius(block.rect, const Radius.circular(8));
      canvas.drawRRect(
        r,
        Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.72 + frac * 0.2),
      );
      canvas.drawRRect(
        r,
        Paint()
          ..color = const Color(0xFF0EA5E9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      // Fracture lines appear as ice takes hits
      if (hp < block.maxHp) {
        canvas.drawLine(
          block.rect.topLeft + const Offset(4, 18),
          block.rect.bottomRight - const Offset(4, 24),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.9)
            ..strokeWidth = 2.2,
        );
      }
    }
  }

  void _paintSoapBubbles(Canvas canvas) {
    for (var i = 0; i < engine.level.soapBubbles.length; i++) {
      if (engine.poppedBubbles.contains(i)) continue;
      final sb = engine.level.soapBubbles[i];
      final c = engine.currentBubbleCenter(i);
      canvas.drawCircle(
        c,
        sb.radius,
        Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: 0.55),
      );
      canvas.drawCircle(
        c,
        sb.radius,
        Paint()
          ..color = AppColors.azure.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        c + Offset(-sb.radius * 0.35, -sb.radius * 0.35),
        4,
        Paint()..color = Colors.white,
      );
    }
  }

  void _paintPortals(Canvas canvas) {
    for (final p in engine.level.portals) {
      // Blue Entry Portal
      canvas.drawOval(
        Rect.fromCenter(center: p.entry, width: p.radius * 1.4, height: p.radius * 2.1),
        Paint()..color = AppColors.azure.withValues(alpha: 0.25),
      );
      canvas.drawOval(
        Rect.fromCenter(center: p.entry, width: p.radius * 1.4, height: p.radius * 2.1),
        Paint()
          ..color = AppColors.azure
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5,
      );
      // Orange Exit Portal
      canvas.drawOval(
        Rect.fromCenter(center: p.exit, width: p.radius * 2.1, height: p.radius * 1.4),
        Paint()..color = AppColors.gold.withValues(alpha: 0.25),
      );
      canvas.drawOval(
        Rect.fromCenter(center: p.exit, width: p.radius * 2.1, height: p.radius * 1.4),
        Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5,
      );
    }
  }

  void _paintWindVane(Canvas canvas) {
    final vane = engine.level.windVane;
    if (vane == null) return;
    canvas.drawCircle(
      vane.center,
      vane.radius,
      Paint()
        ..color = (engine.draftInverted ? AppColors.mint : AppColors.gold)
            .withValues(alpha: 0.22),
    );
    canvas.save();
    canvas.translate(vane.center.dx, vane.center.dy);
    canvas.rotate(engine.vaneAngle);
    canvas.drawLine(
      Offset(-vane.radius + 4, 0),
      Offset(vane.radius - 4, 0),
      Paint()
        ..color = engine.draftInverted ? AppColors.mint : AppColors.goldLip
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset.zero, 6, Paint()..color = AppColors.ink);
    canvas.restore();
  }

  void _paintSpongePad(Canvas canvas) {
    final sp = engine.level.spongePad;
    if (sp == null) return;
    final ratio = (engine.spongeHits / sp.capacity).clamp(0.0, 1.0);
    final col = Color.lerp(const Color(0xFFFDE047), const Color(0xFFA16207), ratio)!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(sp.rect, const Radius.circular(8)),
      Paint()..color = col,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(sp.rect, const Radius.circular(8)),
      Paint()
        ..color = const Color(0xFFCA8A04)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintSensorEye(Canvas canvas) {
    final sc = engine.level.sensorCenter;
    if (sc == null) return;
    final stunned = engine.sensorStunTimer > 0;
    canvas.drawCircle(sc, 24, Paint()..color = AppColors.ink);
    canvas.drawCircle(
      sc,
      14,
      Paint()..color = stunned ? AppColors.mint : AppColors.coral,
    );
    canvas.drawCircle(sc + const Offset(-4, -4), 4, Paint()..color = Colors.white);
  }

  void _paintCarouselDecoys(Canvas canvas) {
    final tx = engine.currentToiletX;
    final rimY = engine.currentBowlRimY;
    final isGold = engine.carouselActiveSlot == 0;
    canvas.drawCircle(
      Offset(tx, rimY - 46),
      10,
      Paint()..color = isGold ? AppColors.gold : const Color(0xFFE2E8F0),
    );
    if (!isGold) {
      canvas.drawCircle(
        Offset(tx - 16, rimY - 12),
        10,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
      canvas.drawCircle(
        Offset(tx + 16, rimY - 12),
        10,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
  }

  void _paintSplitDuelP2Character(Canvas canvas) {
    // Player 2 character mirrored on right edge at X=852!
    const px = 852.0;
    const py = WorldMetrics.floorY;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(px - 18, py - 82, 16, 76), const Radius.circular(7)),
      Paint()..color = AppColors.violetLip,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(px + 2, py - 82, 16, 76), const Radius.circular(7)),
      Paint()..color = AppColors.violetLip,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(px - 22, py - 156, 44, 78), const Radius.circular(14)),
      Paint()..color = AppColors.violet,
    );
    canvas.drawCircle(const Offset(px - 2, py - 190), 26, Paint()..color = const Color(0xFFF5C6A5));
    // P2 left-pointing aim arrow
    final origin = engine.p2NozzleOrigin;
    final rad = (180.0 - engine.p2AngleDeg) * math.pi / 180.0;
    final len = 50.0 + engine.p2Force * 88.0;
    final knob = Offset(origin.dx + math.cos(rad) * len, origin.dy - math.sin(rad) * len);
    canvas.drawLine(
      origin,
      knob,
      Paint()
        ..color = AppColors.violet
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(knob, 7, Paint()..color = AppColors.violet);
  }

  void _paintFogModifier(Canvas canvas) {
    final fogRect = const Rect.fromLTWH(560, 120, 400, 355);
    canvas.drawRRect(
      RRect.fromRectAndRadius(fogRect, const Radius.circular(32)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
  }

  void _paintGhostArc(Canvas canvas) {
    final pts = ghostArc;
    if (pts == null || pts.length < 2) return;
    // Distinct violet ghost vs live azure trajectory.
    for (var i = 0; i < pts.length; i++) {
      final pt = pts[i];
      if (pt.length < 2) continue;
      final alpha = (1.0 - i / pts.length) * 0.55;
      canvas.drawCircle(
        Offset(pt[0], pt[1]),
        2.8,
        Paint()..color = AppColors.violet.withValues(alpha: alpha),
      );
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
        ? _painterLabel('sleepHey', 'HEY!')
        : (engine.noiseLevel > 0.6
            ? _painterLabel('sleepAlert', '!?')
            : _painterLabel('sleepZzz', 'Zzz'));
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
          text: TextSpan(
            text: _painterLabel('bankMirror', 'BANK MIRROR'),
            style: const TextStyle(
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
    final polish = quality == null || quality!.allows(Fx.impactPolish);
    var i = 0;
    for (final d in engine.decals) {
      final wobble = polish ? 1.0 + ((i % 3) - 1) * 0.12 : 1.0;
      final tilt = polish ? ((i % 5) - 2) * 0.08 : 0.0;
      canvas.save();
      canvas.translate(d.x, d.y);
      if (tilt.abs() > 0.001) canvas.rotate(tilt);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: d.radiusX * 2 * wobble,
          height: d.radiusY * 2 / wobble,
        ),
        Paint()
          ..color = AppColors.streamEdge
              .withValues(alpha: polish ? 0.48 + (i % 3) * 0.06 : 0.55),
      );
      if (polish && i.isEven) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(d.radiusX * 0.2, -d.radiusY * 0.15),
            width: d.radiusX * 0.7,
            height: d.radiusY * 0.45,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.12),
        );
      }
      canvas.restore();
      i++;
    }
  }

  void _paintAimGizmo(Canvas canvas) {
    if (engine.isWon || engine.failReason != FailReason.none) return;

    // Stable aim origin + knob so the solid arrow and dotted sight stay locked.
    final origin = engine.aimNozzleOrigin;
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

    if (showTrajectoryHint || isDraggingAim) {
      final pts = engine.computeSightStub(steps: 18, totalTime: 0.85);
      // Soft guide line through the dots so the arc reads as one path.
      if (pts.length >= 2) {
        final guide = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (var i = 1; i < pts.length; i++) {
          guide.lineTo(pts[i].dx, pts[i].dy);
        }
        canvas.drawPath(
          guide,
          Paint()
            ..color = AppColors.azure.withValues(
              alpha: isDraggingAim ? 0.35 : 0.22,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
      }
      for (var i = 1; i < pts.length; i++) {
        final t = i / (pts.length - 1);
        final alpha = (1.0 - t) * (isDraggingAim ? 0.95 : 0.78);
        final radius = 3.6 - t * 1.6;
        canvas.drawCircle(
          pts[i],
          radius,
          Paint()..color = AppColors.azure.withValues(alpha: alpha),
        );
      }
    }

    final hint = hintArc;
    if (hint != null && hint.length >= 2) {
      for (var i = 0; i < hint.length; i++) {
        final t = i / (hint.length - 1);
        canvas.drawCircle(
          hint[i],
          3.4 - t,
          Paint()..color = AppColors.mint.withValues(alpha: (1 - t) * 0.9),
        );
      }
    }

    final pull = slingshotPullPoint;
    if (pull != null && isDraggingAim) {
      final band = Paint()
        ..color = AppColors.coral.withValues(alpha: 0.85)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(origin + const Offset(0, -8), pull, band);
      canvas.drawLine(origin + const Offset(0, 8), pull, band);
      canvas.drawCircle(pull, 10, Paint()..color = AppColors.gold);
      canvas.drawCircle(pull, 4.5, Paint()..color = Colors.white);
      // Soft max ring around nozzle.
      canvas.drawCircle(
        origin,
        160,
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    final arrowColor = Color.lerp(
      AppColors.azure,
      AppColors.gold,
      engine.aimForce,
    )!;
    if (pull == null) {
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
    }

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

  void _paintRaceGhostStream(Canvas canvas, PhysicsEngine ghost) {
    final pts = ghost.particles;
    if (pts.isEmpty) return;
    final stroke = Paint()
      ..color = AppColors.azure.withValues(alpha: 0.32)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = AppColors.azure.withValues(alpha: 0.28);

    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      if (a.owner != b.owner ||
          a.emissionId != b.emissionId ||
          (b.seq - a.seq).abs() > 2) {
        continue;
      }
      final distSq =
          (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
      if (distSq >= 1900.0) continue;
      canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), stroke);
    }
    for (final p in pts) {
      if (p.owner != 1) continue;
      canvas.drawCircle(Offset(p.x, p.y), p.radius * 1.5, dot);
    }
  }

  void _paintStreamAndParticles(Canvas canvas) {
    final pts = engine.particles;
    if (pts.isEmpty) return;

    final (edgeColor, coreColor) = _streamColors(0);

    if (engine.currentPhysics.spread < 0.48 &&
        streamStyle != StreamStyle.rainbowPrism) {
      // Soft metaball liquid outer sheath + shiny specular sheen line
      final glowPaint = Paint()
        ..color = coreColor.withValues(alpha: 0.34)
        ..strokeWidth = 10.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      final ribbonPaint = Paint()
        ..color = edgeColor.withValues(alpha: 0.80)
        ..strokeWidth = 6.4
        ..strokeCap = StrokeCap.round;
      final corePaint = Paint()
        ..color = coreColor.withValues(alpha: 0.96)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      final sheenPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;

      for (var i = 1; i < pts.length; i++) {
        final a = pts[i - 1];
        final b = pts[i];
        if (a.owner == b.owner &&
            a.emissionId == b.emissionId &&
            (b.seq - a.seq).abs() <= 2) {
          final distSq = (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
          if (distSq < 1900.0) {
            final pA = Offset(a.x, a.y);
            final pB = Offset(b.x, b.y);
            if (a.owner == 2) {
              canvas.drawLine(
                pA,
                pB,
                Paint()
                  ..color = AppColors.violet.withValues(alpha: 0.85)
                  ..strokeWidth = 6.0
                  ..strokeCap = StrokeCap.round,
              );
            } else {
              canvas.drawLine(pA, pB, glowPaint);
              canvas.drawLine(pA, pB, ribbonPaint);
              canvas.drawLine(pA, pB, corePaint);
              canvas.drawLine(
                pA - const Offset(0, 1.4),
                pB - const Offset(0, 1.4),
                sheenPaint,
              );
            }
          }
        }
      }
    }

    for (var i = 0; i < pts.length; i++) {
      final p = pts[i];
      final colors = p.owner == 2
          ? (AppColors.violetLip, AppColors.violet)
          : _streamColors(p.seq);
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
      // Length-gradient highlight + refraction sheen (Canvas ≈ shader).
      final alongT = (i / math.max(1, pts.length - 1)).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(p.radius * 0.15, -p.radius * 0.35),
          width: p.radius * (0.7 + alongT * 0.4),
          height: p.radius * 0.45,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28 + alongT * 0.22),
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

      // Tiny ricochet / foam droplets near impacts.
      if (p.bounced &&
          (quality == null || quality!.allows(Fx.impactPolish)) &&
          i % 3 == 0) {
        canvas.drawCircle(
          Offset(p.x + 4, p.y - 5),
          1.8,
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
        canvas.drawCircle(
          Offset(p.x - 5, p.y - 3),
          1.3,
          Paint()..color = colors.$2.withValues(alpha: 0.45),
        );
      }
    }
  }

  (Color edge, Color core) _streamColors(int seq) {
    final remapped = streamPalette;
    late final (Color, Color) base;
    if (remapped != null && streamStyle == StreamStyle.classic) {
      base = (remapped.streamEdge, remapped.streamCore);
    } else {
      base = _streamColorsRaw(seq);
    }
    if (streamBoost <= 0.01) return base;
    final hotEdge = Color.lerp(base.$1, const Color(0xFFFFB020), streamBoost)!;
    final hotCore = Color.lerp(base.$2, const Color(0xFFFFF7D6), streamBoost)!;
    return (hotEdge, hotCore);
  }

  (Color edge, Color core) _streamColorsRaw(int seq) {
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
      StreamStyle.custom => () {
          final base = customStreamColor ?? const Color(0xFF38BDF8);
          final edge = Color.lerp(base, Colors.black, 0.24) ?? base;
          final core = Color.lerp(base, Colors.white, 0.42) ?? base;
          return (edge, core);
        }(),
      StreamStyle.lavaGlow =>
        (const Color(0xFFEA580C), const Color(0xFFFDE047)),
      StreamStyle.mintTea =>
        (const Color(0xFF0F766E), const Color(0xFFA7F3D0)),
      StreamStyle.neonPulse => (
          HSLColor.fromAHSL(1.0, 300 + (seq % 20) * 2.0, 0.95, 0.55).toColor(),
          HSLColor.fromAHSL(1.0, 300 + (seq % 20) * 2.0, 0.90, 0.78).toColor(),
        ),
    };
  }

  void _paintBursts(Canvas canvas) {
    final polish = quality == null || quality!.allows(Fx.impactPolish);
    for (final b in engine.bursts) {
      final life = b.life.clamp(0.0, 1.0);
      final r = b.radius * life.clamp(0.3, 1.0);
      canvas.drawCircle(
        Offset(b.x, b.y),
        r,
        Paint()..color = b.color.withValues(alpha: life),
      );
      // Bullseye gold ring pop on warm/gold bursts.
      if (polish &&
          life > 0.35 &&
          (b.color == AppColors.gold ||
              (b.color.r > 0.85 && b.color.g > 0.65 && b.color.b < 0.45))) {
        canvas.drawCircle(
          Offset(b.x, b.y),
          r * 1.65,
          Paint()
            ..color = AppColors.gold.withValues(alpha: life * 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        canvas.drawCircle(
          Offset(b.x, b.y),
          r * 0.45,
          Paint()..color = Colors.white.withValues(alpha: life * 0.65),
        );
      }
    }
  }

  void _paintCallouts(Canvas canvas) {
    final resolver = resolveCallout;
    if (resolver == null) return;
    for (final c in engine.callouts) {
      final alpha = c.life.clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: resolver(c.id, count: c.count),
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
  bool shouldRepaint(covariant BathroomPainter oldDelegate) {
    // When driven by `repaint:` Listenable, skip expensive equality checks.
    if (_repaintListenable != null) {
      if (!identical(oldDelegate.raceGhostEngine, raceGhostEngine)) {
        return true;
      }
      final oldPts = oldDelegate.raceGhostEngine?.particles.length ?? 0;
      final newPts = raceGhostEngine?.particles.length ?? 0;
      return oldPts != newPts;
    }
    return oldDelegate.raceGhostEngine != raceGhostEngine ||
        (oldDelegate.raceGhostEngine?.particles.length ?? 0) !=
            (raceGhostEngine?.particles.length ?? 0);
  }
}
