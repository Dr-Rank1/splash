import '../data/economy_config.dart' as data;
import '../models/game_models.dart';

/// Map / chapter-chest facade — values live in [data.EconomyConfig].
class EconomyConfig {
  EconomyConfig._();

  static const int chapterChestMidStars = data.EconomyConfig.chapterChestMidStars;
  static const int chapterChestFullStars =
      data.EconomyConfig.chapterChestFullStars;
  static const int chapterChestMidCoins = data.EconomyConfig.chapterChestMidCoins;
  static const int chapterChestFullCoins =
      data.EconomyConfig.chapterChestFullCoins;
  static const SupplyKind chapterChestFullSupply = SupplyKind.extraChance;
  static const int heatCoinBonusPercent =
      data.EconomyConfig.heatCoinBonusPercent;

  static String chestKey(int chapterIndex, int threshold) =>
      '$chapterIndex:$threshold';
}
