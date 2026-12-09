import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/engine/physics_engine.dart';
import 'package:splash_arcade/models/game_models.dart';

/// Coarse aim/force sweep proving each Ch.7–8 stage has at least one winning shot.
void main() {
  // Recorded winning (angle, force) pairs from the seeded sweep below.
  // Updated when level tuning changes — sweep prints replacements.
  const recordedWins = <int, (double, double)>{
    37: (33.0, 0.40),
    38: (18.0, 0.65),
    39: (18.0, 0.60),
    40: (54.0, 0.40),
    41: (18.0, 0.60),
    42: (14.0, 0.60),
    43: (30.0, 0.50),
    44: (14.0, 0.32),
    45: (14.0, 0.72),
    46: (50.0, 0.40),
    47: (14.0, 0.68),
    48: (54.0, 0.36),
  };

  test('catalog exposes 48 stages and 8 chapters', () {
    expect(LevelCatalog.allCampaignAndPuzzles.length, 48);
    expect(LevelCatalog.chapterCount, 8);
    expect(LevelCatalog.maxStars, 144);
  });

  test('recorded shots clear each new stage (or sweep finds one)', () {
    for (var index = 37; index <= 48; index++) {
      final level = LevelCatalog.forCampaignIndex(index);
      expect(level.index, index);

      final recorded = recordedWins[index]!;
      if (_tryWin(level, recorded.$1, recorded.$2, seed: index * 17)) {
        continue;
      }

      final found = _sweepWin(level, seed: index * 17);
      expect(
        found,
        isNotNull,
        reason: 'Stage $index (${level.title}) has no winning coarse shot',
      );
      // ignore: avoid_print
      print('Stage $index winning shot: angle=${found!.$1} force=${found.$2}');
    }
  });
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
  // Pressure-switch stages need the gate path; leave lid as designed.
  engine.setAim(angleDeg: angle, force: force);
  engine.isFlowing = true;
  for (var i = 0; i < 60 * 22; i++) {
    engine.step(1 / 60);
    if (engine.isWon) return true;
    if (engine.failReason != FailReason.none) return false;
  }
  return engine.isWon;
}

(double, double)? _sweepWin(LevelConfig level, {required int seed}) {
  for (var a = 14.0; a <= 58.0; a += 2.0) {
    for (var f = 0.32; f <= 0.80; f += 0.04) {
      if (_tryWin(level, a, f, seed: seed)) {
        return (a, f);
      }
    }
  }
  return null;
}
