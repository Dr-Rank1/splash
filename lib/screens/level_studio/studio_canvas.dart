import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../engine/physics_engine.dart';
import '../../studio/studio_level.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Interactive world canvas for Level Studio (drag / rotate / scale).
class StudioCanvas extends StatefulWidget {
  const StudioCanvas({
    super.key,
    required this.level,
    required this.selectedId,
    required this.onSelect,
    required this.onMoveCommit,
    required this.onLiveMove,
  });

  final StudioLevel level;
  final String? selectedId;
  final ValueChanged<String?> onSelect;
  final void Function(StudioObject updated) onMoveCommit;
  final void Function(StudioObject updated) onLiveMove;

  @override
  State<StudioCanvas> createState() => _StudioCanvasState();
}

class _StudioCanvasState extends State<StudioCanvas> {
  Offset? _dragStart;
  StudioObject? _dragOrigin;
  _Handle? _handle;

  StudioObject? get _selected {
    final id = widget.selectedId;
    if (id == null) return null;
    for (final o in widget.level.objects) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / WorldMetrics.width,
          constraints.maxHeight / WorldMetrics.height,
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) {
            final world = _toWorld(d.localPosition, scale);
            final hit = _hitObject(world);
            widget.onSelect(hit?.id);
          },
          onPanStart: (d) {
            final world = _toWorld(d.localPosition, scale);
            final sel = _selected;
            if (sel != null) {
              _handle = _pickHandle(sel, world);
              if (_handle != null) {
                _dragStart = world;
                _dragOrigin = sel;
                return;
              }
            }
            final hit = _hitObject(world);
            widget.onSelect(hit?.id);
            if (hit != null) {
              _handle = _Handle.move;
              _dragStart = world;
              _dragOrigin = hit;
            }
          },
          onPanUpdate: (d) {
            final origin = _dragOrigin;
            final start = _dragStart;
            final handle = _handle;
            if (origin == null || start == null || handle == null) return;
            final world = _toWorld(d.localPosition, scale);
            final delta = world - start;
            widget.onLiveMove(_applyHandle(origin, handle, delta, world));
          },
          onPanEnd: (_) {
            final origin = _dragOrigin;
            final start = _dragStart;
            final handle = _handle;
            if (origin != null && start != null && handle != null) {
              // Commit last live state from level (already updated via live).
              final cur = widget.level.objects
                  .where((o) => o.id == origin.id)
                  .firstOrNull;
              if (cur != null) widget.onMoveCommit(cur);
            }
            _dragStart = null;
            _dragOrigin = null;
            _handle = null;
          },
          child: CustomPaint(
            size: Size(
              WorldMetrics.width * scale,
              WorldMetrics.height * scale,
            ),
            painter: _StudioPainter(
              level: widget.level,
              selectedId: widget.selectedId,
              scale: scale,
              gridColor: t.line.withValues(alpha: 0.35),
              ink: t.ink,
              azure: t.azure,
              mint: t.mint,
              coral: t.coral,
              gold: t.gold,
              violet: t.violet,
            ),
          ),
        );
      },
    );
  }

  Offset _toWorld(Offset local, double scale) => local / scale;

  StudioObject? _hitObject(Offset world) {
    for (final o in widget.level.objects.reversed) {
      if (o.hitTest(world)) return o;
    }
    return null;
  }

  _Handle? _pickHandle(StudioObject o, Offset world) {
    final scaleHandle = Offset(o.x + o.radius * o.scale + 14, o.y);
    if ((world - scaleHandle).distance < 16) return _Handle.scale;
    final rotHandle = Offset(o.x, o.y - o.radius * o.scale - 18);
    if ((world - rotHandle).distance < 16) return _Handle.rotate;
    if (o.hitTest(world)) return _Handle.move;
    return null;
  }

  StudioObject _applyHandle(
    StudioObject origin,
    _Handle handle,
    Offset delta,
    Offset world,
  ) {
    switch (handle) {
      case _Handle.move:
        final nx = StudioLevel.snap(origin.x + delta.dx);
        final ny = StudioLevel.snap(origin.y + delta.dy);
        if (origin.kind == StudioObjectKind.mirror) {
          final dx = (origin.x2 ?? origin.x) - origin.x;
          final dy = (origin.y2 ?? origin.y) - origin.y;
          return origin.copyWith(x: nx, y: ny, x2: nx + dx, y2: ny + dy);
        }
        return origin.copyWith(x: nx, y: ny);
      case _Handle.scale:
        final dist = (world - Offset(origin.x, origin.y)).distance;
        final sc = (dist / origin.radius).clamp(0.5, 2.5);
        return origin.copyWith(scale: double.parse(sc.toStringAsFixed(2)));
      case _Handle.rotate:
        final ang = math.atan2(world.dy - origin.y, world.dx - origin.x) *
            180 /
            math.pi;
        return origin.copyWith(rotationDeg: StudioLevel.snap(ang));
    }
  }
}

enum _Handle { move, scale, rotate }

class _StudioPainter extends CustomPainter {
  _StudioPainter({
    required this.level,
    required this.selectedId,
    required this.scale,
    required this.gridColor,
    required this.ink,
    required this.azure,
    required this.mint,
    required this.coral,
    required this.gold,
    required this.violet,
  });

  final StudioLevel level;
  final String? selectedId;
  final double scale;
  final Color gridColor;
  final Color ink;
  final Color azure;
  final Color mint;
  final Color coral;
  final Color gold;
  final Color violet;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale);
    // Soft scene wash.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, WorldMetrics.width, WorldMetrics.height),
      Paint()..color = const Color(0xFF0B1C2C),
    );
    final g = Paint()..color = gridColor;
    for (var x = 0.0; x <= WorldMetrics.width; x += StudioLevel.snapGrid * 2) {
      canvas.drawLine(Offset(x, 0), Offset(x, WorldMetrics.height), g);
    }
    for (var y = 0.0; y <= WorldMetrics.height; y += StudioLevel.snapGrid * 2) {
      canvas.drawLine(Offset(0, y), Offset(WorldMetrics.width, y), g);
    }

    // Target marker.
    canvas.drawCircle(
      Offset(level.toiletX, level.bowlRimY),
      level.bowlHalfWidth,
      Paint()
        ..color = azure.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      Offset(level.toiletX, level.bowlRimY + 18),
      10,
      Paint()..color = azure,
    );

    for (final o in level.objects) {
      final selected = o.id == selectedId;
      final color = switch (o.kind) {
        StudioObjectKind.bumper => coral,
        StudioObjectKind.mirror => mint,
        StudioObjectKind.bouncePad => gold,
        StudioObjectKind.splitter => violet,
        StudioObjectKind.slowMo => azure,
        StudioObjectKind.windTunnel => mint,
        StudioObjectKind.gravityFlip => violet,
        _ => ink,
      };
      final paint = Paint()
        ..color = color.withValues(alpha: selected ? 0.9 : 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 3 : 2;
      final fill = Paint()..color = color.withValues(alpha: 0.18);

      switch (o.kind) {
        case StudioObjectKind.mirror:
          canvas.drawLine(
            Offset(o.x, o.y),
            Offset(o.x2 ?? o.x + 80, o.y2 ?? o.y),
            paint..strokeWidth = 4,
          );
        case StudioObjectKind.windTunnel:
        case StudioObjectKind.gravityFlip:
          final r = Rect.fromCenter(
            center: Offset(o.x, o.y),
            width: o.w * o.scale,
            height: o.h * o.scale,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(6)),
            fill,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(6)),
            paint,
          );
        default:
          canvas.drawCircle(Offset(o.x, o.y), o.radius * o.scale, fill);
          canvas.drawCircle(Offset(o.x, o.y), o.radius * o.scale, paint);
      }

      if (selected) {
        canvas.drawCircle(
          Offset(o.x + o.radius * o.scale + 14, o.y),
          7,
          Paint()..color = gold,
        );
        canvas.drawCircle(
          Offset(o.x, o.y - o.radius * o.scale - 18),
          7,
          Paint()..color = mint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StudioPainter oldDelegate) =>
      oldDelegate.level != level ||
      oldDelegate.selectedId != selectedId ||
      oldDelegate.scale != scale;
}
