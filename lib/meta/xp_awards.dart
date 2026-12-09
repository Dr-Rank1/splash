import '../data/economy_config.dart';
import '../models/game_models.dart';

/// Computes XP granted from a cleared [LevelResult] / mode context.
class XpAwards {
  XpAwards._();

  static int fromLevelResult(
    LevelResult result, {
    required GameMode mode,
    bool missionBonus = false,
  }) {
    var xp = 0;
    xp += result.stars * EconomyConfig.xpPerStar;
    xp += result.bullseyeHits * EconomyConfig.xpPerBullseye;
    if (result.maxCombo >= 5) {
      xp += (result.maxCombo ~/ 5) * EconomyConfig.xpPerComboTier;
    }
    xp += EconomyConfig.xpPerModeClear;
    if (mode == GameMode.blitz) xp += EconomyConfig.xpBlitzBonus;
    if (mode == GameMode.daily) xp += EconomyConfig.xpDailyBonus;
    if (mode == GameMode.bossRush) xp += EconomyConfig.xpBossBonus;
    if (missionBonus) xp += EconomyConfig.xpMissionClaim;
    return xp.clamp(0, EconomyConfig.xpAwardCapPerClear);
  }
}
