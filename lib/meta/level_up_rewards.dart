import '../data/economy_config.dart';
import '../models/game_models.dart';

/// Rewards granted when reaching [level].
class LevelUpReward {
  const LevelUpReward({
    required this.level,
    required this.coins,
    this.supply,
    this.hat,
    this.stream,
    this.pet,
  });

  final int level;
  final int coins;
  final SupplyKind? supply;
  final CharacterHat? hat;
  final StreamStyle? stream;
  final CompanionPet? pet;
}

class LevelUpRewards {
  LevelUpRewards._();

  static LevelUpReward forLevel(int level) {
    SupplyKind? supply;
    if (level > 0 && level % EconomyConfig.levelUpSupplyEvery == 0) {
      supply = SupplyKind.values.firstWhere(
        (s) => s.id == EconomyConfig.levelUpSupplyId,
        orElse: () => SupplyKind.extraTime,
      );
    }
    CharacterHat? hat;
    StreamStyle? stream;
    CompanionPet? pet;
    if (EconomyConfig.levelUpCosmeticLevels.contains(level)) {
      final idx = EconomyConfig.levelUpCosmeticLevels.indexOf(level);
      if (idx == 0) {
        hat = CharacterHat.propellerCap;
      } else if (idx == 1) {
        stream = StreamStyle.sparklingSoda;
      } else {
        pet = CompanionPet.rubberDuck;
      }
    }
    return LevelUpReward(
      level: level,
      coins: EconomyConfig.levelUpCoins,
      supply: supply,
      hat: hat,
      stream: stream,
      pet: pet,
    );
  }

  /// Applies [levels] onto [progress] (coins / supplies / unlocks).
  static PlayerProgress apply(PlayerProgress progress, List<int> levels) {
    if (levels.isEmpty) return progress;
    var coins = progress.coins;
    final supplies = Map<SupplyKind, int>.from(progress.supplies);
    final hats = {...progress.unlockedHats};
    final streams = {...progress.unlockedStreams};
    final pets = {...progress.unlockedPets};
    for (final level in levels) {
      final r = forLevel(level);
      coins = (coins + r.coins).clamp(0, 99999);
      if (r.supply != null) {
        final cur = supplies[r.supply!] ?? 0;
        supplies[r.supply!] = (cur + 1).clamp(0, r.supply!.maxStock);
      }
      if (r.hat != null) hats.add(r.hat!);
      if (r.stream != null) streams.add(r.stream!);
      if (r.pet != null) pets.add(r.pet!);
    }
    return progress.copyWith(
      coins: coins,
      supplies: supplies,
      unlockedHats: hats,
      unlockedStreams: streams,
      unlockedPets: pets,
    );
  }
}
