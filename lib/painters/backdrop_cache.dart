import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'scene_backdrops.dart';

/// Caches the mostly-static scene backdrop as a [ui.Picture] keyed by scene
/// size/theme so only animated layers redraw every frame.
class BackdropCache {
  BackdropCache();

  ui.Picture? _picture;
  String? _key;
  Size? _size;

  void dispose() {
    _picture?.dispose();
    _picture = null;
    _key = null;
    _size = null;
  }

  /// Real-clock sky is bucketed to hour so we do not rebuild every frame.
  static int clockBucket(bool realClockSky) {
    if (!realClockSky) return -1;
    return DateTime.now().hour;
  }

  String _buildKey({
    required LevelScene scene,
    required BathroomTheme theme,
    required Size size,
    required int clockBucket,
    required double minX,
    required double maxX,
  }) {
    return '${scene.name}|${theme.id}|${size.width.toStringAsFixed(1)}x'
        '${size.height.toStringAsFixed(1)}|$clockBucket|'
        '${minX.toStringAsFixed(0)}|${maxX.toStringAsFixed(0)}';
  }

  /// Draws a cached static backdrop (sky letterbox + scene props without motion).
  void paintCached({
    required Canvas canvas,
    required Size size,
    required Rect worldRect,
    required LevelScene scene,
    required RoomThemePalette palette,
    required bool realClockSky,
    required double minX,
    required double maxX,
    required double floorScreenY,
  }) {
    final key = _buildKey(
      scene: scene,
      theme: palette.theme,
      size: size,
      clockBucket: clockBucket(realClockSky),
      minX: minX,
      maxX: maxX,
    );

    if (_picture == null || _key != key || _size != size) {
      _picture?.dispose();
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder);
      final edge = SceneBackdropRenderer.edgeColorsFor(scene, palette);

      final fullSkyRect = Rect.fromLTWH(0, 0, size.width, floorScreenY);
      c.drawRect(
        fullSkyRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [edge.$1, edge.$2],
          ).createShader(fullSkyRect),
      );
      c.drawRect(
        Rect.fromLTWH(0, floorScreenY, size.width, size.height - floorScreenY),
        Paint()..color = edge.$3,
      );

      c.save();
      c.translate(worldRect.left, worldRect.top);
      final scale = worldRect.width / 1000.0;
      c.scale(scale, scale);
      // Static pass: reducedMotion=true freezes ambient backdrop animation.
      // minX/maxX already include ultra-wide padding from the painter.
      SceneBackdropRenderer.paintBackdrop(
        c,
        scene: scene,
        palette: palette,
        minX: minX,
        maxX: maxX,
        ambientTime: 0.0,
        reducedMotion: true,
      );
      c.restore();

      _picture = recorder.endRecording();
      _key = key;
      _size = size;
    }

    canvas.drawPicture(_picture!);
  }
}
