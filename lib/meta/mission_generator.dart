import 'dart:math' as math;

import '../data/economy_config.dart';
import 'mission_models.dart';

/// Deterministic daily / weekly mission packs from a date/week seed.
class MissionGenerator {
  MissionGenerator._();

  static const _templates = <({MissionKind kind, int min, int max, bool weeklyOk})>[
    (kind: MissionKind.bullseyes, min: 10, max: 25, weeklyOk: true),
    (kind: MissionKind.clearLowMess, min: 1, max: 3, weeklyOk: true),
    (kind: MissionKind.playBlitz, min: 1, max: 2, weeklyOk: true),
    (kind: MissionKind.reachCombo, min: 8, max: 15, weeklyOk: true),
    (kind: MissionKind.collectRings, min: 6, max: 15, weeklyOk: true),
    (kind: MissionKind.winNoSupplies, min: 1, max: 3, weeklyOk: true),
    (kind: MissionKind.clearStages, min: 2, max: 5, weeklyOk: true),
    (kind: MissionKind.earnStars, min: 3, max: 9, weeklyOk: true),
  ];

  /// Daily pack for [dayKey] (`YYYY-MM-DD`).
  static List<MissionInstance> dailyFor(String dayKey) {
    return _pack(
      seed: _seed('d:$dayKey'),
      count: EconomyConfig.dailyMissionCount,
      weekly: false,
      idPrefix: 'd_$dayKey',
    );
  }

  /// Weekly pack for [weekKey] (`YYYY-Www`).
  static List<MissionInstance> weeklyFor(String weekKey) {
    return _pack(
      seed: _seed('w:$weekKey'),
      count: EconomyConfig.weeklyMissionCount,
      weekly: true,
      idPrefix: 'w_$weekKey',
    );
  }

  /// Reroll a single daily mission slot (deterministic from day + slot + salt).
  static MissionInstance rerollDaily({
    required String dayKey,
    required int slot,
    required int salt,
    required Set<MissionKind> avoid,
  }) {
    final rng = math.Random(_seed('r:$dayKey:$slot:$salt'));
    final pool = _templates
        .where((t) => !avoid.contains(t.kind))
        .toList(growable: false);
    final pick = pool.isEmpty
        ? _templates[rng.nextInt(_templates.length)]
        : pool[rng.nextInt(pool.length)];
    final target = pick.min + rng.nextInt(math.max(1, pick.max - pick.min + 1));
    return MissionInstance(
      id: 'd_${dayKey}_reroll_${slot}_$salt',
      kind: pick.kind,
      target: target,
      progress: 0,
      claimed: false,
      weekly: false,
      rewardCoins: EconomyConfig.missionClaimCoinsDaily,
    );
  }

  static List<MissionInstance> _pack({
    required int seed,
    required int count,
    required bool weekly,
    required String idPrefix,
  }) {
    final rng = math.Random(seed);
    final used = <MissionKind>{};
    final out = <MissionInstance>[];
    var guard = 0;
    while (out.length < count && guard < 64) {
      guard++;
      final pick = _templates[rng.nextInt(_templates.length)];
      if (used.contains(pick.kind)) continue;
      if (weekly && !pick.weeklyOk) continue;
      used.add(pick.kind);
      final span = math.max(1, pick.max - pick.min + 1);
      var target = pick.min + rng.nextInt(span);
      if (weekly) target = (target * 2).clamp(pick.min, pick.max * 3);
      out.add(
        MissionInstance(
          id: '${idPrefix}_${out.length}_${pick.kind.name}',
          kind: pick.kind,
          target: target,
          progress: 0,
          claimed: false,
          weekly: weekly,
          rewardCoins: weekly
              ? EconomyConfig.missionClaimCoinsWeekly
              : EconomyConfig.missionClaimCoinsDaily,
        ),
      );
    }
    return out;
  }

  static int _seed(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0x7fffffff;
    }
    return h == 0 ? 1 : h;
  }
}
