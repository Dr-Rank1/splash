import 'dart:math' as math;

import '../data/economy_config.dart';
import '../models/game_models.dart';

/// Optional per-stage medal objectives.
enum SideQuestKind {
  bankShot,
  underParTime,
  combo12,
  noLidHits,
  collectAllRings,
  messUnder10,
}

class SideQuestDef {
  const SideQuestDef({
    required this.id,
    required this.kind,
  });

  final String id;
  final SideQuestKind kind;

  String get medalKey => id;
}

/// Generates 3 deterministic side quests from stage tags / gadgets.
class SideQuestGenerator {
  SideQuestGenerator._();

  static List<SideQuestDef> forLevel(LevelConfig level) {
    final rng = math.Random(_seed(level.index * 7919 + level.scene.index));
    final pool = <SideQuestKind>[
      SideQuestKind.combo12,
      SideQuestKind.messUnder10,
      SideQuestKind.underParTime,
      if (level.deflectors.isNotEmpty || level.bumpers.isNotEmpty)
        SideQuestKind.bankShot,
      if (level.hasLiftableLid) SideQuestKind.noLidHits,
      if (level.coinRings.isNotEmpty) SideQuestKind.collectAllRings,
    ];
    // Ensure unique kinds.
    final picked = <SideQuestKind>[];
    final shuffled = [...pool]..shuffle(rng);
    for (final k in shuffled) {
      if (picked.contains(k)) continue;
      picked.add(k);
      if (picked.length >= EconomyConfig.sideQuestsPerStage) break;
    }
    while (picked.length < EconomyConfig.sideQuestsPerStage) {
      for (final k in SideQuestKind.values) {
        if (!picked.contains(k)) {
          picked.add(k);
          break;
        }
      }
    }
    return [
      for (var i = 0; i < picked.length; i++)
        SideQuestDef(
          id: 'sq_${level.index}_${picked[i].name}',
          kind: picked[i],
        ),
    ];
  }

  /// Quest ids completed by this clear (not yet claimed).
  static List<String> completedIds({
    required LevelConfig level,
    required LevelResult result,
    required Set<String> alreadyEarned,
  }) {
    final defs = forLevel(level);
    final ringTarget = level.coinRings.length;
    final out = <String>[];
    for (final d in defs) {
      if (alreadyEarned.contains(d.id)) continue;
      final ok = switch (d.kind) {
        SideQuestKind.bankShot => result.wasBankWin || result.bankedHits >= 1,
        SideQuestKind.underParTime => result.elapsedSec <= _parSec(level),
        SideQuestKind.combo12 => result.maxCombo >= 12,
        SideQuestKind.noLidHits => result.closedLidHits == 0,
        SideQuestKind.collectAllRings =>
          ringTarget == 0
              ? false
              : result.coinRingsCollected >= ringTarget ||
                  result.coinsEarned >= ringTarget * 4,
        SideQuestKind.messUnder10 => result.messPercent < 0.10,
      };
      if (ok) out.add(d.id);
    }
    return out;
  }

  static double _parSec(LevelConfig level) {
    // Soft par: scales mildly with stage index.
    return 45.0 + (level.index.clamp(1, 36) * 1.2);
  }

  static int _seed(int v) {
    var h = v ^ 0x9e3779b9;
    h = (h ^ (h >> 16)) * 0x85ebca6b;
    h = (h ^ (h >> 13)) * 0xc2b2ae35;
    return (h ^ (h >> 16)) & 0x7fffffff;
  }
}
