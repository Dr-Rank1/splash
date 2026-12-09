import 'package:flutter/material.dart';

import '../../ui/tokens/splash_tokens.dart';
import 'path_layout.dart';

/// Dashed winding path; completed segments draw solid gold.
class ChapterPathPainter extends CustomPainter {
  ChapterPathPainter({
    required this.nodes,
    required this.completedThroughIndex,
    required this.gold,
    required this.line,
    required this.dashPhase,
  });

  final List<Offset> nodes;
  final int completedThroughIndex;
  final Color gold;
  final Color line;
  final double dashPhase;

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.length < 2) return;
    final full = ChapterPathLayout.pathThrough(nodes);

    final pending = Paint()
      ..color = line.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    _drawDashed(canvas, full, pending, dashPhase);

    if (completedThroughIndex <= 0) return;
    final doneNodes = nodes.take(completedThroughIndex + 1).toList();
    if (doneNodes.length < 2) return;
    final donePath = ChapterPathLayout.pathThrough(doneNodes);
    final donePaint = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(donePath, donePaint);
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint, double phase) {
    for (final metric in path.computeMetrics()) {
      var distance = phase % 14;
      while (distance < metric.length) {
        final next = (distance + 8).clamp(0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next.toDouble()), paint);
        distance += 14;
      }
    }
  }

  @override
  bool shouldRepaint(covariant ChapterPathPainter oldDelegate) {
    return oldDelegate.nodes != nodes ||
        oldDelegate.completedThroughIndex != completedThroughIndex ||
        oldDelegate.dashPhase != dashPhase;
  }
}

extension ChapterPathTokens on BuildContext {
  Color get pathGold => tokens.gold;
  Color get pathLine => tokens.line;
}
