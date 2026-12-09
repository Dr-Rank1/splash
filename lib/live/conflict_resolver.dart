import 'dart:math' as math;

import '../models/game_models.dart';

/// How cloud vs local progress should be applied.
enum SyncResolution {
  /// Keep [local] unchanged (no cloud doc / identical).
  keepLocal,

  /// Apply automatic merge of local + remote.
  merged,

  /// Ask the player which save to keep.
  choose,
}

/// Result of comparing / merging two [PlayerProgress] snapshots.
class SyncDecision {
  const SyncDecision({
    required this.resolution,
    required this.merged,
    this.heavyDivergence = false,
  });

  final SyncResolution resolution;
  final PlayerProgress merged;
  final bool heavyDivergence;
}

/// Pure conflict policy for cloud save (unit-tested, no Firebase).
///
/// - Union unlocked sets + achievements
/// - Max stars, scores, records, highestUnlockedLevel
/// - Coins + supplies from the side with the later [PlayerProgress.updatedAtMs]
/// - [SyncResolution.choose] only when both sides diverge heavily
class ConflictResolver {
  ConflictResolver._();

  /// Level unlock gap or coin gap that counts as “heavy”.
  static const int heavyLevelDelta = 4;
  static const int heavyCoinDelta = 150;
  static const int heavyStarDelta = 12;

  static bool isHeavyDivergence(PlayerProgress a, PlayerProgress b) {
    final levelGap =
        (a.highestUnlockedLevel - b.highestUnlockedLevel).abs();
    final coinGap = (a.coins - b.coins).abs();
    final starGap = (a.totalStars - b.totalStars).abs();
    return levelGap >= heavyLevelDelta ||
        coinGap >= heavyCoinDelta ||
        starGap >= heavyStarDelta;
  }

  /// Prefer [local] when timestamps equal.
  static PlayerProgress economyFromNewer(
    PlayerProgress local,
    PlayerProgress remote,
  ) {
    final localNewer = local.updatedAtMs >= remote.updatedAtMs;
    final src = localNewer ? local : remote;
    return local.copyWith(coins: src.coins, supplies: src.supplies);
  }

  /// Auto-merge per product policy (never drops the better record).
  static PlayerProgress merge(PlayerProgress local, PlayerProgress remote) {
    final stars = <int, int>{...local.starsByLevel};
    for (final e in remote.starsByLevel.entries) {
      stars[e.key] = math.max(stars[e.key] ?? 0, e.value);
    }
    final accuracy = <int, double>{...local.bestAccuracyByLevel};
    for (final e in remote.bestAccuracyByLevel.entries) {
      accuracy[e.key] = math.max(accuracy[e.key] ?? 0.0, e.value);
    }
    final hits = <String, int>{...local.hitsByTarget};
    for (final e in remote.hitsByTarget.entries) {
      hits[e.key] = math.max(hits[e.key] ?? 0, e.value);
    }

    final economy = economyFromNewer(local, remote);
    final newerMs = math.max(local.updatedAtMs, remote.updatedAtMs);

    final sameWeek = local.weeklyGauntletWeekKey != null &&
        local.weeklyGauntletWeekKey == remote.weeklyGauntletWeekKey;
    final weeklyDepth = sameWeek
        ? math.max(local.weeklyGauntletBestDepth, remote.weeklyGauntletBestDepth)
        : (remote.weeklyGauntletWeekKey != null &&
                remote.weeklyGauntletWeekKey != local.weeklyGauntletWeekKey
            ? remote.weeklyGauntletBestDepth
            : local.weeklyGauntletBestDepth);

    final bestTime = <int, double>{...local.bestTimeByLevel};
    for (final e in remote.bestTimeByLevel.entries) {
      final cur = bestTime[e.key];
      bestTime[e.key] = cur == null ? e.value : math.min(cur, e.value);
    }
    final taMedals = <int, int>{...local.timeAttackMedalByLevel};
    for (final e in remote.timeAttackMedalByLevel.entries) {
      taMedals[e.key] = math.max(taMedals[e.key] ?? 0, e.value);
    }

    return local.copyWith(
      highestUnlockedLevel: math.max(
        local.highestUnlockedLevel,
        remote.highestUnlockedLevel,
      ),
      starsByLevel: stars,
      bestAccuracyByLevel: accuracy,
      endlessBestScore:
          math.max(local.endlessBestScore, remote.endlessBestScore),
      endlessBestStreak:
          math.max(local.endlessBestStreak, remote.endlessBestStreak),
      totalFlushes: math.max(local.totalFlushes, remote.totalFlushes),
      coins: economy.coins,
      supplies: economy.supplies,
      blitzBestCount: math.max(local.blitzBestCount, remote.blitzBestCount),
      unlockedHats: {...local.unlockedHats, ...remote.unlockedHats},
      unlockedStreams: {...local.unlockedStreams, ...remote.unlockedStreams},
      unlockedPets: {...local.unlockedPets, ...remote.unlockedPets},
      unlockedThemes: {...local.unlockedThemes, ...remote.unlockedThemes},
      earnedAchievements: {
        ...local.earnedAchievements,
        ...remote.earnedAchievements,
      },
      dailyStreakCount:
          math.max(local.dailyStreakCount, remote.dailyStreakCount),
      bossRushBest: math.max(local.bossRushBest, remote.bossRushBest),
      gauntletBestDepth:
          math.max(local.gauntletBestDepth, remote.gauntletBestDepth),
      weeklyGauntletBestDepth: weeklyDepth,
      weeklyGauntletWeekKey:
          remote.weeklyGauntletWeekKey ?? local.weeklyGauntletWeekKey,
      hitsByTarget: hits,
      claimedChapterChests: {
        ...local.claimedChapterChests,
        ...remote.claimedChapterChests,
      },
      totalPlaySeconds:
          math.max(local.totalPlaySeconds, remote.totalPlaySeconds),
      playerXp: math.max(local.playerXp, remote.playerXp),
      sideQuestMedals: {...local.sideQuestMedals, ...remote.sideQuestMedals},
      loginStreak: math.max(local.loginStreak, remote.loginStreak),
      loginFreezeCharges:
          math.max(local.loginFreezeCharges, remote.loginFreezeCharges),
      ghostTapesByLevel: {
        ...remote.ghostTapesByLevel,
        ...local.ghostTapesByLevel,
      },
      bestTimeByLevel: bestTime,
      timeAttackMedalByLevel: taMedals,
      removeAds: local.removeAds || remote.removeAds,
      starterPackPurchased:
          local.starterPackPurchased || remote.starterPackPurchased,
      updatedAtMs: newerMs,
    );
  }

  /// Decide sync action. [chooseLocal] / [chooseRemote] force a side after UI.
  static SyncDecision decide(
    PlayerProgress local,
    PlayerProgress? remote, {
    bool? preferLocal,
  }) {
    if (remote == null) {
      return SyncDecision(
        resolution: SyncResolution.keepLocal,
        merged: local,
      );
    }
    if (preferLocal == true) {
      return SyncDecision(
        resolution: SyncResolution.merged,
        merged: local.copyWith(
          updatedAtMs: math.max(local.updatedAtMs, remote.updatedAtMs) + 1,
        ),
        heavyDivergence: isHeavyDivergence(local, remote),
      );
    }
    if (preferLocal == false) {
      return SyncDecision(
        resolution: SyncResolution.merged,
        merged: remote.copyWith(
          // Keep local settings/privacy flags.
          analyticsConsent: local.analyticsConsent,
          sfxEnabled: local.sfxEnabled,
          masterVolume: local.masterVolume,
          musicVolume: local.musicVolume,
          sfxVolume: local.sfxVolume,
          ambienceVolume: local.ambienceVolume,
          localeCode: local.localeCode,
          uiThemeMode: local.uiThemeMode,
          updatedAtMs: math.max(local.updatedAtMs, remote.updatedAtMs) + 1,
        ),
        heavyDivergence: isHeavyDivergence(local, remote),
      );
    }
    if (isHeavyDivergence(local, remote)) {
      return SyncDecision(
        resolution: SyncResolution.choose,
        merged: merge(local, remote),
        heavyDivergence: true,
      );
    }
    return SyncDecision(
      resolution: SyncResolution.merged,
      merged: merge(local, remote),
    );
  }
}
