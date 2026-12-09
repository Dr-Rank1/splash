import 'dart:math' as math;
import 'dart:ui';

import '../engine/physics_engine.dart';

/// Result of mapping a slingshot drag into aim + haptic bookkeeping.
class SlingshotDragResult {
  const SlingshotDragResult({
    required this.angleDeg,
    required this.force,
    required this.forceRatio,
    required this.snapped,
    required this.forceTickQuarter,
  });

  final double angleDeg;
  final double force;

  /// 0–1 relative to [WorldMetrics] force range.
  final double forceRatio;

  /// True when angle was snapped to 0° or 45°.
  final bool snapped;

  /// Highest crossed quarter (0, 1, 2, 3, 4) for haptic ticks at 25/50/75/100%.
  final int forceTickQuarter;
}

/// Pure slingshot mapping: pull back to shoot forward.
///
/// [dragStart]/[dragCurrent] is the finger path. Shot direction is the
/// opposite of the drag vector (pulling a rubber band). Force scales with
/// pull length into [WorldMetrics.minForce]–[WorldMetrics.maxForce] with a
/// soft approach to the max ring.
SlingshotDragResult slingshotAimFromDrag({
  required Offset dragStart,
  required Offset dragCurrent,
  required bool aimSnap,
  double softMaxPullPx = 160.0,
}) {
  final pull = dragCurrent - dragStart;
  final shot = -pull; // opposite of drag
  final pullLen = pull.distance;

  // Soft max: asymptotic approach to 1.0 as pull grows past softMaxPullPx.
  final soft = 1.0 - math.exp(-pullLen / softMaxPullPx);
  final force = (WorldMetrics.minForce +
          (WorldMetrics.maxForce - WorldMetrics.minForce) * soft)
      .clamp(WorldMetrics.minForce, WorldMetrics.maxForce);

  // World +y is down; game aim uses positive angle = up.
  var angleDeg = math.atan2(-shot.dy, shot.dx) * 180.0 / math.pi;

  var snapped = false;
  if (aimSnap) {
    final snappedAngle = _snapAngle(angleDeg);
    if (snappedAngle != null) {
      angleDeg = snappedAngle;
      snapped = true;
    }
  }

  angleDeg = angleDeg.clamp(
    WorldMetrics.minAngleDeg,
    WorldMetrics.maxAngleDeg,
  );

  final forceRatio = ((force - WorldMetrics.minForce) /
          (WorldMetrics.maxForce - WorldMetrics.minForce))
      .clamp(0.0, 1.0);
  final tick = (forceRatio * 4).floor().clamp(0, 4);

  return SlingshotDragResult(
    angleDeg: angleDeg,
    force: force,
    forceRatio: forceRatio,
    snapped: snapped,
    forceTickQuarter: tick,
  );
}

/// Soft detent near 0° and 45° (within 4°).
double? _snapAngle(double angleDeg) {
  const targets = [0.0, 45.0];
  for (final t in targets) {
    if ((angleDeg - t).abs() <= 4.0) return t;
  }
  return null;
}

/// True when a world-space point is in the slingshot drag zone (left ~72%).
bool isInSlingshotZone(Offset worldPos, {double worldWidth = 1000.0}) {
  return worldPos.dx <= worldWidth * 0.72;
}

/// Returns newly crossed force-tick quarters between previous and next ratio.
List<int> crossedForceTicks({
  required double previousRatio,
  required double nextRatio,
}) {
  final out = <int>[];
  for (final q in [1, 2, 3, 4]) {
    final threshold = q / 4.0;
    if (previousRatio < threshold && nextRatio >= threshold) {
      out.add(q);
    }
  }
  return out;
}
