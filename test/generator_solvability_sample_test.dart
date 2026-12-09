import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/engine/physics_engine.dart';
import 'package:splash_arcade/models/game_models.dart';

/// Sampled campaign stages — each must admit at least one coarse winning shot.
/// Late-chapter samples reuse recorded angles from `ch78_solvability_test`.
void main() {
  // Skip finale/boss stages that need precise aim beyond a coarse sweep.
  const sample = <int, (double, double)?>{
    1: (32.0, 0.49),
    6: null,
    12: null,
    18: null,
    37: (33.0, 0.40),
    42: (14.0, 0.60),
    48: (54.0, 0.36),
  };

  test('sampled campaign stages are solvable', () {
    for (final entry in sample.entries) {
      final index = entry.key;
      final level = LevelCatalog.forCampaignIndex(index);
      expect(level.index, index);
      final hint = entry.value;
      if (hint != null &&
          _tryWin(level, hint.$1, hint.$2, seed: index * 31)) {
        continue;
      }
      final found = _sweepWin(level, seed: index * 31);
      expect(
        found,
        isNotNull,
        reason: 'Stage $index (${level.title}) has no winning coarse shot',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 4)));
}

(double, double)? _sweepWin(LevelConfig level, {required int seed}) {
  for (var a = 14.0; a <= 58.0; a += 2.0) {
    for (var f = 0.32; f <= 0.80; f += 0.04) {
      if (_tryWin(level, a, f, seed: seed)) return (a, f);
    }
  }
  return null;
}

bool _tryWin(
  LevelConfig level,
  double angle,
  double force, {
  required int seed,
}) {
  final engine = PhysicsEngine(level: level, randomSeed: seed);
  if (level.startsWithLidClosed || level.hasLiftableLid) {
    engine.lidOpen = true;
  }
  engine.setAim(angleDeg: angle, force: force);
  engine.isFlowing = true;
  for (var i = 0; i < 60 * 22; i++) {
    engine.step(1 / 60);
    if (engine.isWon) return true;
    if (engine.failReason != FailReason.none) return false;
  }
  return engine.isWon;
}
