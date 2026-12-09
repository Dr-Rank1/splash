import '../models/game_models.dart';

/// Google Play Games leaderboard / achievement ID placeholders.
///
/// Replace with console values before a Play Store release. See
/// `docs/live-services-setup.md`.
class PgsIds {
  PgsIds._();

  static const String leaderboardEndless = 'PGS_LB_ENDLESS';
  static const String leaderboardBlitz = 'PGS_LB_BLITZ';
  static const String leaderboardBossRush = 'PGS_LB_BOSS_RUSH';
  static const String leaderboardWeeklyGauntlet = 'PGS_LB_WEEKLY_GAUNTLET';
  static const String leaderboardDaily = 'PGS_LB_DAILY';

  static String? achievementFor(AchievementId id) => switch (id) {
        AchievementId.sniper => 'PGS_ACH_SNIPER',
        AchievementId.billiardPro => 'PGS_ACH_BILLIARD',
        AchievementId.gentleman => 'PGS_ACH_GENTLEMAN',
        AchievementId.comboMaster => 'PGS_ACH_COMBO',
        AchievementId.stealthGhost => 'PGS_ACH_STEALTH',
        AchievementId.blitzRunner => 'PGS_ACH_BLITZ',
        AchievementId.dailyVictor => 'PGS_ACH_DAILY',
        AchievementId.campaignChampion => 'PGS_ACH_CHAMPION',
      };
}
