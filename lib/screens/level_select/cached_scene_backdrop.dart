import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../painters/scene_backdrops.dart';
import '../../theme/app_theme.dart';
import '../../models/game_models.dart';

/// Soft, cached vector backdrop for a chapter page using [SceneBackdropRenderer].
class CachedSceneBackdrop extends StatefulWidget {
  const CachedSceneBackdrop({
    super.key,
    required this.scene,
    required this.gradient,
    this.reducedMotion = false,
  });

  final LevelScene scene;
  final Gradient gradient;
  final bool reducedMotion;

  @override
  State<CachedSceneBackdrop> createState() => _CachedSceneBackdropState();
}

class _CachedSceneBackdropState extends State<CachedSceneBackdrop> {
  ui.Picture? _picture;
  Size? _pictureSize;

  @override
  void didUpdateWidget(covariant CachedSceneBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _picture?.dispose();
      _picture = null;
      _pictureSize = null;
    }
  }

  @override
  void dispose() {
    _picture?.dispose();
    super.dispose();
  }

  void _ensurePicture(Size size) {
    if (_picture != null && _pictureSize == size) return;
    _picture?.dispose();
    const world = Size(1000, 560);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final palette = RoomThemePalette.resolve(BathroomTheme.sunnyLoft, 1);
    SceneBackdropRenderer.paintBackdrop(
      canvas,
      scene: widget.scene,
      palette: palette,
      minX: 0,
      maxX: world.width,
      ambientTime: 0,
      reducedMotion: true,
    );
    _picture = recorder.endRecording();
    _pictureSize = size;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _ensurePicture(size);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _PicturePainter(picture: _picture),
              size: size,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.55),
                    Colors.white.withValues(alpha: 0.25),
                    Colors.white.withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
            DecoratedBox(decoration: BoxDecoration(gradient: widget.gradient)),
          ],
        );
      },
    );
  }
}

class _PicturePainter extends CustomPainter {
  _PicturePainter({required this.picture});

  final ui.Picture? picture;

  @override
  void paint(Canvas canvas, Size size) {
    final pic = picture;
    if (pic == null) return;
    canvas.save();
    // Scene backdrops assume ~1000×560 world; scale to fit.
    final sx = size.width / 1000.0;
    final sy = size.height / 560.0;
    canvas.scale(sx, sy);
    canvas.drawPicture(pic);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PicturePainter oldDelegate) =>
      oldDelegate.picture != picture;
}
