import '../models/game_models.dart';

/// Tunable coin/supply rewards for meta progression (not physics).
class EconomyConfig {
  EconomyConfig._();

  /// Mid-chapter chest threshold (stars earned within one chapter).
  static const int chapterChestMidStars = 9;

  /// Full-chapter chest threshold (all stages 3★ in a 6-stage chapter).
  static const int chapterChestFullStars = 18;

  static const int chapterChestMidCoins = 40;
  static const int chapterChestFullCoins = 80;

  /// Supply granted with the full-chapter chest.
  static const SupplyKind chapterChestFullSupply = SupplyKind.extraChance;

  /// Coin bonus percent per active heat modifier (matches existing +30%).
  static const int heatCoinBonusPercent = 30;

  static String chestKey(int chapterIndex, int threshold) =>
      '$chapterIndex:$threshold';
}
