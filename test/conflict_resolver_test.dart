import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/live/conflict_resolver.dart';
import 'package:splash_arcade/models/game_models.dart';

PlayerProgress base({
  int level = 6,
  int coins = 100,
  int stars = 0,
  int updatedAtMs = 1000,
  int endless = 0,
}) {
  final starsMap = <int, int>{
    if (stars > 0) 1: stars.clamp(0, 3),
  };
  // Spread remaining stars across levels for totalStars checks.
  var left = stars - (starsMap[1] ?? 0);
  var i = 2;
  while (left > 0) {
    final add = left.clamp(0, 3);
    starsMap[i] = add;
    left -= add;
    i++;
  }
  return PlayerProgress.initial().copyWith(
    highestUnlockedLevel: level,
    coins: coins,
    starsByLevel: starsMap,
    updatedAtMs: updatedAtMs,
    endlessBestScore: endless,
  );
}

void main() {
  group('ConflictResolver', () {
    test('union unlocks and max records', () {
      final local = base(level: 8, endless: 50).copyWith(
        unlockedHats: {CharacterHat.stageDefault, CharacterHat.crown},
      );
      final remote = base(level: 10, endless: 80, updatedAtMs: 500).copyWith(
        unlockedHats: {CharacterHat.stageDefault, CharacterHat.wizardHat},
      );
      final m = ConflictResolver.merge(local, remote);
      expect(m.highestUnlockedLevel, 10);
      expect(m.endlessBestScore, 80);
      expect(m.unlockedHats.contains(CharacterHat.crown), isTrue);
      expect(m.unlockedHats.contains(CharacterHat.wizardHat), isTrue);
    });

    test('coins and supplies follow later updatedAt', () {
      final local = base(coins: 200, updatedAtMs: 2000).copyWith(
        supplies: {SupplyKind.extraTime: 2},
      );
      final remote = base(coins: 50, updatedAtMs: 1000).copyWith(
        supplies: {SupplyKind.extraTime: 5},
      );
      final m = ConflictResolver.merge(local, remote);
      expect(m.coins, 200);
      expect(m.stockOf(SupplyKind.extraTime), 2);

      final m2 = ConflictResolver.merge(
        base(coins: 10, updatedAtMs: 100),
        base(coins: 999, updatedAtMs: 9000),
      );
      expect(m2.coins, 999);
    });

    test('heavy divergence requests choose', () {
      final local = base(level: 3, coins: 20, stars: 3);
      final remote = base(level: 20, coins: 500, stars: 40, updatedAtMs: 50);
      final d = ConflictResolver.decide(local, remote);
      expect(d.resolution, SyncResolution.choose);
      expect(d.heavyDivergence, isTrue);
    });

    test('mild divergence auto-merges', () {
      final local = base(level: 8, coins: 100, stars: 6);
      final remote = base(level: 9, coins: 110, stars: 8, updatedAtMs: 50);
      final d = ConflictResolver.decide(local, remote);
      expect(d.resolution, SyncResolution.merged);
      expect(d.merged.highestUnlockedLevel, 9);
    });

    test('preferLocal / preferRemote after dialog', () {
      final local = base(level: 3, coins: 20);
      final remote = base(level: 20, coins: 500, updatedAtMs: 50);
      final keep = ConflictResolver.decide(local, remote, preferLocal: true);
      expect(keep.merged.highestUnlockedLevel, 3);
      final take = ConflictResolver.decide(local, remote, preferLocal: false);
      expect(take.merged.highestUnlockedLevel, 20);
    });

    test('null remote keeps local', () {
      final local = base();
      final d = ConflictResolver.decide(local, null);
      expect(d.resolution, SyncResolution.keepLocal);
    });
  });
}
