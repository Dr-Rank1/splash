import 'dart:math' as math;
import 'dart:ui';

/// Generates winding S-curve node positions for a chapter map.
class ChapterPathLayout {
  ChapterPathLayout._();

  /// Returns [count] points along a cubic S-curve inside [size] with padding.
  static List<Offset> nodePositions(Size size, int count) {
    if (count <= 0) return const [];
    final padX = size.width * 0.12;
    final padY = size.height * 0.18;
    final w = size.width - padX * 2;
    final h = size.height - padY * 2;
    final points = <Offset>[];
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.5 : i / (count - 1);
      // Two cubics forming an S: left→right then right→left.
      final xWave = 0.5 + 0.42 * math.sin(t * math.pi * 1.15 - 0.2);
      final y = padY + h * t;
      final x = padX + w * xWave.clamp(0.08, 0.92);
      points.add(Offset(x, y));
    }
    return points;
  }

  /// Smooth path through [nodes] using mid-point quadratic segments.
  static Path pathThrough(List<Offset> nodes) {
    final path = Path();
    if (nodes.isEmpty) return path;
    path.moveTo(nodes.first.dx, nodes.first.dy);
    for (var i = 1; i < nodes.length; i++) {
      final prev = nodes[i - 1];
      final curr = nodes[i];
      final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
      path.quadraticBezierTo(prev.dx, prev.dy + (curr.dy - prev.dy) * 0.35, mid.dx, mid.dy);
      path.quadraticBezierTo(curr.dx, curr.dy - (curr.dy - prev.dy) * 0.35, curr.dx, curr.dy);
    }
    return path;
  }
}
