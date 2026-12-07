import 'dart:math' as math;
import 'dart:ui';

import 'package:forge2d/forge2d.dart';

import '../models/game_models.dart';

/// Read-only snapshot of a dynamic Box2D rigid prop in world coordinates (1000x560).
class RigidPropSnapshot {
  const RigidPropSnapshot({
    required this.kind,
    required this.center,
    required this.angleRad,
    required this.halfWidth,
    required this.halfHeight,
    required this.radius,
    required this.knocked,
  });

  final PhysicsPropKind kind;
  final Offset center;
  final double angleRad;
  final double halfWidth;
  final double halfHeight;
  final double radius;
  final bool knocked;
}

class _TrackedProp {
  _TrackedProp({
    required this.spec,
    required this.body,
    required this.spawnCenter,
  });

  final PhysicsPropSpec spec;
  final Body body;
  final Offset spawnCenter;
  bool rewardClaimed = false;
  double hitCooldown = 0.0;
}

/// Real Box2D v3 rigid-body physics world (`forge2d`) simulating knockable
/// ducks, cup stacks, beach balls, and hinged seesaws inside levels.
class RigidPropWorld {
  RigidPropWorld({
    required List<PhysicsPropSpec> specs,
    required this.floorY,
    double gravityY = 12.5,
  }) {
    _world = World(
      gravity: Vector2(0, gravityY),
      definition: WorldDef(
        gravity: Vector2(0, gravityY),
        enableSleep: true,
        enableContinuous: true,
      ),
    );
    _createBounds();
    for (final s in specs) {
      addProp(s);
    }
  }

  static const double _pxPerMeter = 100.0;
  final double floorY;
  late final World _world;
  final List<_TrackedProp> _props = [];
  bool _disposed = false;

  void _createBounds() {
    final floorBody = _world.createBody(
      BodyDef(
        type: BodyType.static,
        position: Vector2(5.0, (floorY + 25.0) / _pxPerMeter),
      ),
    );
    floorBody.createShape(
      Polygon.box(6.0, 0.25),
      ShapeDef(
        material: SurfaceMaterial(friction: 0.45, restitution: 0.28),
      ),
    );

    final rightWall = _world.createBody(
      BodyDef(
        type: BodyType.static,
        position: Vector2(9.85, 2.5),
      ),
    );
    rightWall.createShape(
      Polygon.box(0.2, 3.5),
      ShapeDef(
        material: SurfaceMaterial(friction: 0.2, restitution: 0.45),
      ),
    );

    final leftWall = _world.createBody(
      BodyDef(
        type: BodyType.static,
        position: Vector2(0.15, 2.5),
      ),
    );
    leftWall.createShape(
      Polygon.box(0.2, 3.5),
      ShapeDef(
        material: SurfaceMaterial(friction: 0.2, restitution: 0.45),
      ),
    );
  }

  void addProp(PhysicsPropSpec spec) {
    if (_disposed) return;
    final posMeters = Vector2(
      spec.center.dx / _pxPerMeter,
      spec.center.dy / _pxPerMeter,
    );

    if (spec.kind == PhysicsPropKind.seesaw) {
      final anchor = _world.createBody(
        BodyDef(type: BodyType.static, position: posMeters),
      );
      final plank = _world.createBody(
        BodyDef(
          type: BodyType.dynamic,
          position: posMeters,
          rotation: Rot.fromAngle(spec.angle),
          angularDamping: 0.65,
        ),
      );
      plank.createShape(
        Polygon.box(
          spec.halfWidth / _pxPerMeter,
          spec.halfHeight / _pxPerMeter,
        ),
        ShapeDef(
          density: 1.4,
          material: SurfaceMaterial(friction: 0.35, restitution: 0.45),
        ),
      );
      _world.createRevoluteJoint(
        RevoluteJointDef(
          bodyA: anchor,
          bodyB: plank,
          enableSpring: true,
          hertz: 1.6,
          dampingRatio: 0.42,
          enableLimit: true,
          lowerAngle: -0.68,
          upperAngle: 0.68,
        ),
      );
      _props.add(
        _TrackedProp(spec: spec, body: plank, spawnCenter: spec.center),
      );
      return;
    }

    final restitution = switch (spec.kind) {
      PhysicsPropKind.beachBall => 0.84,
      PhysicsPropKind.rubberDuck => 0.56,
      PhysicsPropKind.cup => 0.24,
      PhysicsPropKind.seesaw => 0.45,
    };
    final density = switch (spec.kind) {
      PhysicsPropKind.beachBall => 0.55,
      PhysicsPropKind.rubberDuck => 0.85,
      PhysicsPropKind.cup => 0.72,
      PhysicsPropKind.seesaw => 1.4,
    };

    final body = _world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: posMeters,
        rotation: Rot.fromAngle(spec.angle),
        linearDamping: 0.12,
        angularDamping: 0.22,
      ),
    );
    final material = SurfaceMaterial(friction: 0.42, restitution: restitution);
    switch (spec.kind) {
      case PhysicsPropKind.beachBall || PhysicsPropKind.rubberDuck:
        body.createShape(
          Circle(radius: spec.radius / _pxPerMeter),
          ShapeDef(density: density, material: material),
        );
      case PhysicsPropKind.cup:
        body.createShape(
          Polygon.box(
            spec.halfWidth / _pxPerMeter,
            spec.halfHeight / _pxPerMeter,
          ),
          ShapeDef(density: density, material: material),
        );
      case PhysicsPropKind.seesaw:
        break;
    }

    _props.add(
      _TrackedProp(spec: spec, body: body, spawnCenter: spec.center),
    );
  }

  void step(double dt) {
    if (_disposed || _props.isEmpty) return;
    final clamped = dt.clamp(1 / 120.0, 1 / 30.0);
    _world.step(clamped, subStepCount: 4);
    for (final p in _props) {
      if (p.hitCooldown > 0) {
        p.hitCooldown = math.max(0.0, p.hitCooldown - dt);
      }
    }
  }

  /// Checks whether a stream droplet intersects any rigid prop, applies real
  /// Box2D impulse at the contact point, and returns collision feedback.
  ({bool hit, Offset normal, bool freshlyKnocked, Offset propCenter})?
      applyStreamHit({
    required double x,
    required double y,
    required double vx,
    required double vy,
  }) {
    if (_disposed || _props.isEmpty) return null;
    final worldPtMeters = Vector2(x / _pxPerMeter, y / _pxPerMeter);

    for (final p in _props) {
      final bodyPos = p.body.position;
      final bx = bodyPos.x * _pxPerMeter;
      final by = bodyPos.y * _pxPerMeter;

      var collided = false;
      Offset worldNormal = const Offset(0, -1);

      if (p.spec.kind == PhysicsPropKind.beachBall ||
          p.spec.kind == PhysicsPropKind.rubberDuck) {
        final dx = x - bx;
        final dy = y - by;
        final r = p.spec.radius + 5.0;
        final dSq = dx * dx + dy * dy;
        if (dSq <= r * r && dSq > 0.001) {
          collided = true;
          final d = math.sqrt(dSq);
          worldNormal = Offset(dx / d, dy / d);
        }
      } else {
        final local = p.body.localPoint(worldPtMeters);
        final lx = local.x * _pxPerMeter;
        final ly = local.y * _pxPerMeter;
        final hw = p.spec.halfWidth + 4.0;
        final hh = p.spec.halfHeight + 4.0;
        if (lx.abs() <= hw && ly.abs() <= hh) {
          collided = true;
          final ang = p.body.angle;
          final localNormal = (hw - lx.abs()) < (hh - ly.abs())
              ? Offset(lx >= 0 ? 1.0 : -1.0, 0.0)
              : Offset(0.0, ly >= 0 ? 1.0 : -1.0);
          final c = math.cos(ang);
          final s = math.sin(ang);
          worldNormal = Offset(
            localNormal.dx * c - localNormal.dy * s,
            localNormal.dx * s + localNormal.dy * c,
          );
        }
      }

      if (!collided) continue;

      final impulseScale = p.spec.kind == PhysicsPropKind.cup ? 0.00075 : 0.00055;
      p.body.applyLinearImpulse(
        Vector2(vx * impulseScale, vy * impulseScale),
        point: worldPtMeters,
      );

      final displacement = (Offset(bx, by) - p.spawnCenter).distance;
      final tilt = p.body.angle.abs();
      final speed = p.body.linearVelocity.length;
      final isKnocked =
          displacement > 26.0 || tilt > 0.42 || speed > 1.35;
      final freshlyKnocked = !p.rewardClaimed && isKnocked;
      if (freshlyKnocked) {
        p.rewardClaimed = true;
      }

      final shouldTriggerSfx = p.hitCooldown <= 0;
      if (shouldTriggerSfx) {
        p.hitCooldown = 0.08;
      }

      return (
        hit: shouldTriggerSfx,
        normal: worldNormal,
        freshlyKnocked: freshlyKnocked,
        propCenter: Offset(bx, by),
      );
    }
    return null;
  }

  List<RigidPropSnapshot> get snapshots {
    if (_disposed) return const [];
    return [
      for (final p in _props)
        RigidPropSnapshot(
          kind: p.spec.kind,
          center: Offset(
            p.body.position.x * _pxPerMeter,
            p.body.position.y * _pxPerMeter,
          ),
          angleRad: p.body.angle,
          halfWidth: p.spec.halfWidth,
          halfHeight: p.spec.halfHeight,
          radius: p.spec.radius,
          knocked: p.rewardClaimed,
        ),
    ];
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _props.clear();
    if (_world.isValid) {
      _world.destroy();
    }
  }
}
