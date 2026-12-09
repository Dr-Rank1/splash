import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/engine/physics_engine.dart';
import 'package:splash_arcade/models/game_models.dart';

LevelConfig _lab({
  List<BouncePad> bouncePads = const [],
  List<SplitterPrism> splitterPrisms = const [],
  List<SlowMoBubbleZone> slowMoZones = const [],
  List<WindTunnel> windTunnels = const [],
  List<GravityFlipStrip> gravityFlipStrips = const [],
  List<PressureSwitchGate> pressureSwitches = const [],
  List<RotatingPaddle> rotatingPaddles = const [],
  double toiletX = 900,
}) {
  return LevelConfig(
    index: 99,
    title: 'Gadget Lab',
    subtitle: 'unit',
    physics: const PhysicsParams(density: 1.0, thrust: 1.0, spread: 0.0),
    toiletX: toiletX,
    bowlRimY: 400,
    bowlHalfWidth: 40,
    targetBowlDrops: 999,
    maxMessDrops: 9999,
    patienceDrainPerSec: 0,
    bladderCapacity: 50,
    bouncePads: bouncePads,
    splitterPrisms: splitterPrisms,
    slowMoZones: slowMoZones,
    windTunnels: windTunnels,
    gravityFlipStrips: gravityFlipStrips,
    pressureSwitches: pressureSwitches,
    rotatingPaddles: rotatingPaddles,
  );
}

void _inject(
  PhysicsEngine engine, {
  required double x,
  required double y,
  required double vx,
  required double vy,
  double fillWeight = 1.0,
}) {
  engine.particles.add(
    StreamParticle(
      x: x,
      y: y,
      vx: vx,
      vy: vy,
      radius: 4.0,
      emissionId: 1,
      seq: engine.particles.length,
      fillWeight: fillWeight,
    ),
  );
}

void main() {
  test('bounce pad reflects with energy gain', () {
    final engine = PhysicsEngine(
      level: _lab(bouncePads: [
        const BouncePad(center: Offset(500, 300), radius: 40, energy: 1.15),
      ]),
      randomSeed: 1,
    );
    engine.isFlowing = false;
    _inject(engine, x: 455, y: 300, vx: 220, vy: 0);
    final speedBefore = 220.0;
    for (var i = 0; i < 12; i++) {
      engine.step(1 / 60);
      if (engine.bumperHits > 0) break;
    }
    expect(engine.bumperHits, greaterThan(0));
    final survivors = engine.particles.where((p) => p.alive).toList();
    expect(survivors, isNotEmpty);
    final speedAfter =
        (survivors.first.vx * survivors.first.vx +
                survivors.first.vy * survivors.first.vy)
            .abs();
    expect(speedAfter, greaterThan(speedBefore * speedBefore * 0.9));
  });

  test('splitter prism yields three children with fillWeight sum 1', () {
    final engine = PhysicsEngine(
      level: _lab(splitterPrisms: [
        const SplitterPrism(center: Offset(420, 250), radius: 28),
      ]),
      randomSeed: 2,
    );
    engine.isFlowing = false;
    _inject(engine, x: 390, y: 250, vx: 180, vy: 0);
    for (var i = 0; i < 20; i++) {
      engine.step(1 / 60);
      final kids = engine.particles.where((p) => p.alive && p.fillWeight < 0.9).toList();
      if (kids.length >= 3) {
        final sum = kids.fold<double>(0, (a, b) => a + b.fillWeight);
        expect(sum, closeTo(1.0, 0.05));
        return;
      }
    }
    fail('splitter never spawned three children');
  });

  test('slow-mo zone reduces travel while inside', () {
    final engine = PhysicsEngine(
      level: _lab(slowMoZones: [
        const SlowMoBubbleZone(
          center: Offset(400, 280),
          radius: 90,
          velocityScale: 0.45,
        ),
      ]),
      randomSeed: 3,
    );
    engine.isFlowing = false;
    _inject(engine, x: 400, y: 280, vx: 300, vy: 0);
    engine.step(1 / 60);
    final p = engine.particles.firstWhere((p) => p.alive);
    // Full-speed travel would be ~5px; slow-mo should be ~2.25px.
    expect(p.x - 400, lessThan(3.5));
    expect(p.x - 400, greaterThan(1.0));
  });

  test('wind tunnel applies directional force', () {
    final engine = PhysicsEngine(
      level: _lab(windTunnels: [
        const WindTunnel(
          rect: Rect.fromLTWH(350, 200, 200, 120),
          forceX: 900,
          forceY: 0,
        ),
      ]),
      randomSeed: 4,
    );
    engine.isFlowing = false;
    _inject(engine, x: 360, y: 250, vx: 40, vy: 0);
    for (var i = 0; i < 20; i++) {
      engine.step(1 / 60);
    }
    final p = engine.particles.firstWhere((p) => p.alive);
    expect(p.vx, greaterThan(100));
  });

  test('pressure switch opens after required drops', () {
    final engine = PhysicsEngine(
      level: _lab(pressureSwitches: [
        PressureSwitchGate(
          switchRect: const Rect.fromLTWH(380, 380, 100, 40),
          requiredDrops: 3,
          gate: const BounceSurface(
            start: Offset(600, 450),
            end: Offset(600, 200),
            label: 'Gate',
          ),
        ),
      ]),
      randomSeed: 5,
    );
    engine.isFlowing = false;
    for (var n = 0; n < 3; n++) {
      _inject(engine, x: 420, y: 395, vx: 10, vy: 20);
      engine.step(1 / 60);
    }
    expect(engine.pressureSwitchOpen.first, isTrue);
  });

  test('gravity flip strip reverses vertical accel sign inside', () {
    final engine = PhysicsEngine(
      level: _lab(gravityFlipStrips: [
        const GravityFlipStrip(rect: Rect.fromLTWH(360, 160, 160, 180)),
      ]),
      randomSeed: 6,
    );
    engine.isFlowing = false;
    _inject(engine, x: 400, y: 240, vx: 20, vy: 40);
    for (var i = 0; i < 8; i++) {
      engine.step(1 / 60);
    }
    final p = engine.particles.firstWhere((p) => p.alive);
    expect(p.vy, lessThan(40));
  });

  test('rotating paddle deflects droplet', () {
    final engine = PhysicsEngine(
      level: _lab(rotatingPaddles: [
        const RotatingPaddle(
          pivot: Offset(400, 320),
          length: 120,
          angularSpeed: 0.0,
          startAngleDeg: 0,
          restitution: 0.9,
        ),
      ]),
      randomSeed: 7,
    );
    engine.isFlowing = false;
    // Cross the horizontal paddle from above.
    _inject(engine, x: 460, y: 280, vx: 10, vy: 220);
    var bounced = false;
    for (var i = 0; i < 40; i++) {
      engine.step(1 / 60);
      for (final p in engine.particles) {
        if (p.bounced || p.vy < 0) bounced = true;
      }
      if (bounced) break;
    }
    expect(bounced, isTrue);
  });
}
