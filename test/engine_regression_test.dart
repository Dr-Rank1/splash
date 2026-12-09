import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/engine/physics_engine.dart';

/// Frozen gameplay fingerprints for scripted seeded shots.
/// Update only when intentionally changing physics outcomes.
class _Baseline {
  const _Baseline({
    required this.stage,
    required this.angle,
    required this.force,
    required this.flowFrames,
    required this.totalSteps,
    required this.bowlProgress,
    required this.messHits,
    required this.isWon,
    required this.events,
  });

  final int stage;
  final double angle;
  final double force;
  final int flowFrames;
  final int totalSteps;
  final double bowlProgress;
  final int messHits;
  final bool isWon;
  final Map<String, int> events;
}

const _seed = 42;

const _baselines = <_Baseline>[
  _Baseline(
    stage: 1,
    angle: 32.0,
    force: 0.49,
    flowFrames: 90,
    totalSteps: 180,
    bowlProgress: 85.5,
    messHits: 0,
    isWon: true,
    events: {'bullseyeHit': 57, 'levelWon': 1},
  ),
  _Baseline(
    stage: 4,
    angle: 34.0,
    force: 0.55,
    flowFrames: 100,
    totalSteps: 200,
    bowlProgress: 17.0,
    messHits: 56,
    isWon: false,
    events: {
      'rimClink': 17,
      'splashIn': 11,
      'floorSplat': 56,
      'bullseyeHit': 4,
      'attemptFailed': 1,
    },
  ),
  _Baseline(
    stage: 12,
    angle: 38.0,
    force: 0.62,
    flowFrames: 110,
    totalSteps: 220,
    bowlProgress: 0.0,
    messHits: 56,
    isWon: false,
    events: {'rimClink': 78, 'floorSplat': 56, 'attemptFailed': 1},
  ),
  _Baseline(
    stage: 26,
    angle: 36.0,
    force: 0.52,
    flowFrames: 120,
    totalSteps: 240,
    bowlProgress: 0.0,
    messHits: 0,
    isWon: false,
    events: {'wheelSpun': 87},
  ),
  _Baseline(
    stage: 31,
    angle: 28.0,
    force: 0.58,
    flowFrames: 120,
    totalSteps: 240,
    bowlProgress: 85.0,
    messHits: 0,
    isWon: true,
    events: {
      'portalWarp': 87,
      'coinPickup': 1,
      'splashIn': 85,
      'levelWon': 1,
    },
  ),
  _Baseline(
    stage: 35,
    angle: 33.0,
    force: 0.50,
    flowFrames: 120,
    totalSteps: 240,
    bowlProgress: 0.0,
    messHits: 57,
    isWon: false,
    events: {'floorSplat': 57, 'attemptFailed': 1},
  ),
];

Map<String, int> _runScripted(PhysicsEngine engine, _Baseline b) {
  final level = engine.level;
  if (level.startsWithLidClosed || level.isSensorBoss) {
    engine.lidOpen = true;
  }
  engine.setAim(angleDeg: b.angle, force: b.force);
  engine.isFlowing = true;
  final eventCounts = <String, int>{};
  for (var i = 0; i < b.totalSteps; i++) {
    if (i == b.flowFrames) engine.isFlowing = false;
    engine.step(1 / 60);
    for (final e in engine.pendingEvents) {
      eventCounts[e.name] = (eventCounts[e.name] ?? 0) + 1;
    }
    engine.pendingEvents.clear();
    if (engine.isWon) break;
  }
  return eventCounts;
}

void main() {
  group('engine regression fingerprints', () {
    for (final b in _baselines) {
      test('stage ${b.stage} scripted shot stays identical', () {
        final engine = PhysicsEngine(
          level: LevelCatalog.forCampaignIndex(b.stage),
          randomSeed: _seed,
        );
        final events = _runScripted(engine, b);
        expect(engine.bowlProgress, closeTo(b.bowlProgress, 1e-9));
        expect(engine.messHits, b.messHits);
        expect(engine.isWon, b.isWon);
        expect(events, b.events);
      });
    }

    test('injectable Random matches seeded Random for stage 1', () {
      final a = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(1),
        randomSeed: _seed,
      );
      final b = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(1),
        randomSeed: _seed,
        rng: null,
      );
      final eventsA = _runScripted(a, _baselines.first);
      final eventsB = _runScripted(b, _baselines.first);
      expect(a.bowlProgress, b.bowlProgress);
      expect(a.messHits, b.messHits);
      expect(a.isWon, b.isWon);
      expect(eventsA, eventsB);
    });
  });
}
