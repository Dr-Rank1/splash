import '../data/economy_config.dart';
import '../models/game_models.dart';
import 'day_clock.dart';
import 'level_up_rewards.dart';
import 'login_calendar.dart';
import 'meta_event_bus.dart';
import 'mission_generator.dart';
import 'mission_models.dart';
import 'side_quests.dart';
import 'xp_awards.dart';
import 'xp_curve.dart';

/// Outcome of applying meta rewards after a clear.
class MetaClearOutcome {
  const MetaClearOutcome({
    required this.progress,
    required this.xpBefore,
    required this.xpGained,
    required this.levelsGained,
    required this.newMedalIds,
  });

  final PlayerProgress progress;
  final int xpBefore;
  final int xpGained;
  final List<int> levelsGained;
  final List<String> newMedalIds;
}

/// Central helpers for missions, XP, login calendar, and side quests.
class MetaProgress {
  MetaProgress._();

  static List<MissionInstance> dailyOf(PlayerProgress p) =>
      MissionInstance.listFromJson(p.dailyMissionsJson);

  static List<MissionInstance> weeklyOf(PlayerProgress p) =>
      MissionInstance.listFromJson(p.weeklyMissionsJson);

  static List<Map<String, dynamic>> _encode(List<MissionInstance> list) =>
      [for (final m in list) m.toJson()];

  /// Refresh daily/weekly packs when the calendar day/week changes.
  static PlayerProgress ensureFresh(
    PlayerProgress progress, [
    DateTime? now,
  ]) {
    final day = DayClock.dayKey(now);
    final week = DayClock.weekKey(now);
    var next = progress;
    if (next.missionsDayKey != day || next.dailyMissionsJson.isEmpty) {
      next = next.copyWith(
        dailyMissionsJson: _encode(MissionGenerator.dailyFor(day)),
        missionsDayKey: day,
        missionRerollDayKey: null,
        missionRerollSalt: 0,
      );
    }
    if (next.missionsWeekKey != week || next.weeklyMissionsJson.isEmpty) {
      next = next.copyWith(
        weeklyMissionsJson: _encode(MissionGenerator.weeklyFor(week)),
        missionsWeekKey: week,
      );
    }
    return next;
  }

  /// Top claimable / incomplete mission for Home peek.
  static MissionInstance? peekMission(PlayerProgress progress) {
    final fresh = ensureFresh(progress);
    final daily = dailyOf(fresh);
    final weekly = weeklyOf(fresh);
    final claimable = [...daily, ...weekly].where((m) => m.claimable);
    if (claimable.isNotEmpty) return claimable.first;
    final open = [...daily, ...weekly].where((m) => !m.claimed);
    if (open.isEmpty) return null;
    open.toList().sort((a, b) => b.fraction.compareTo(a.fraction));
    return open.first;
  }

  static int claimableCount(PlayerProgress progress) {
    final fresh = ensureFresh(progress);
    return [...dailyOf(fresh), ...weeklyOf(fresh)]
        .where((m) => m.claimable)
        .length;
  }

  static bool loginClaimable(PlayerProgress progress, [DateTime? now]) {
    final today = DayClock.dayKey(now);
    return !DayClock.isSameDay(progress.loginLastClaimDayKey, today);
  }

  /// Apply XP, missions, and side-quest medals after a level clear.
  static MetaClearOutcome applyClear({
    required PlayerProgress progress,
    required LevelResult result,
    required GameMode mode,
    required LevelConfig level,
    required bool usedSupplies,
    DateTime? now,
  }) {
    var next = ensureFresh(progress, now);
    final xpBefore = next.playerXp;
    final xpGain = XpAwards.fromLevelResult(result, mode: mode);
    final xpAfter = (xpBefore + xpGain).clamp(0, 1 << 30);
    final levels = XpCurve.levelsGained(xpBefore, xpAfter);
    next = LevelUpRewards.apply(
      next.copyWith(playerXp: xpAfter),
      levels,
    );

    final events = MetaEventBus.eventsFromLevelResult(
      result,
      mode: mode,
      usedSupplies: usedSupplies,
    );
    final daily = MetaEventBus.applyEvents(dailyOf(next), events);
    final weekly = MetaEventBus.applyEvents(weeklyOf(next), events);
    next = next.copyWith(
      dailyMissionsJson: _encode(daily),
      weeklyMissionsJson: _encode(weekly),
    );

    final newMedals = SideQuestGenerator.completedIds(
      level: level,
      result: result,
      alreadyEarned: next.sideQuestMedals,
    );
    if (newMedals.isNotEmpty) {
      next = next.copyWith(
        sideQuestMedals: {...next.sideQuestMedals, ...newMedals},
        coins: (next.coins +
                newMedals.length * EconomyConfig.sideQuestCoins)
            .clamp(0, 99999),
      );
    }

    return MetaClearOutcome(
      progress: next,
      xpBefore: xpBefore,
      xpGained: xpGain,
      levelsGained: levels,
      newMedalIds: newMedals,
    );
  }

  static PlayerProgress claimMission(
    PlayerProgress progress,
    String missionId,
  ) {
    var next = ensureFresh(progress);
    List<MissionInstance> claim(List<MissionInstance> list) {
      return [
        for (final m in list)
          if (m.id == missionId && m.claimable)
            m.copyWith(claimed: true)
          else
            m,
      ];
    }

    final daily = dailyOf(next);
    final weekly = weeklyOf(next);
    final beforeDaily = daily;
    final beforeWeekly = weekly;
    final afterDaily = claim(daily);
    final afterWeekly = claim(weekly);
    MissionInstance? claimed;
    for (var i = 0; i < beforeDaily.length; i++) {
      if (beforeDaily[i].claimable && afterDaily[i].claimed) {
        claimed = beforeDaily[i];
      }
    }
    for (var i = 0; i < beforeWeekly.length; i++) {
      if (beforeWeekly[i].claimable && afterWeekly[i].claimed) {
        claimed = beforeWeekly[i];
      }
    }
    if (claimed == null) return next;

    final xpBefore = next.playerXp;
    final xpAfter =
        (xpBefore + EconomyConfig.xpMissionClaim).clamp(0, 1 << 30);
    final levels = XpCurve.levelsGained(xpBefore, xpAfter);
    next = LevelUpRewards.apply(
      next.copyWith(
        playerXp: xpAfter,
        coins: (next.coins + claimed.rewardCoins).clamp(0, 99999),
        dailyMissionsJson: _encode(afterDaily),
        weeklyMissionsJson: _encode(afterWeekly),
      ),
      levels,
    );
    return next;
  }

  /// One free/paid reroll per day for a daily mission slot.
  static PlayerProgress? rerollDailyMission(
    PlayerProgress progress, {
    required int slot,
    required bool paidWithCoins,
    DateTime? now,
  }) {
    final day = DayClock.dayKey(now);
    var next = ensureFresh(progress, now);
    if (DayClock.isSameDay(next.missionRerollDayKey, day)) {
      return null; // already used today's reroll
    }
    final daily = dailyOf(next);
    if (slot < 0 || slot >= daily.length) return null;
    if (paidWithCoins && next.coins < EconomyConfig.missionRerollCoinCost) {
      return null;
    }
    final avoid = {for (final m in daily) m.kind}..remove(daily[slot].kind);
    final salt = next.missionRerollSalt + 1;
    final replacement = MissionGenerator.rerollDaily(
      dayKey: day,
      slot: slot,
      salt: salt,
      avoid: avoid,
    );
    final updated = [...daily];
    updated[slot] = replacement;
    return next.copyWith(
      dailyMissionsJson: _encode(updated),
      missionRerollDayKey: day,
      missionRerollSalt: salt,
      coins: paidWithCoins
          ? (next.coins - EconomyConfig.missionRerollCoinCost).clamp(0, 99999)
          : next.coins,
    );
  }

  static PlayerProgress? claimLogin(
    PlayerProgress progress, [
    DateTime? now,
  ]) {
    final today = DayClock.dayKey(now);
    final preview = LoginCalendar.preview(
      lastClaimDayKey: progress.loginLastClaimDayKey,
      todayKey: today,
      cycleIndex: progress.loginCycleIndex,
      streak: progress.loginStreak,
      freezeCharges: progress.loginFreezeCharges,
    );
    if (preview.alreadyClaimed) return null;

    var supplies = Map<SupplyKind, int>.from(progress.supplies);
    if (preview.grantSupply) {
      final kind = SupplyKind.values.firstWhere(
        (s) => s.id == EconomyConfig.loginDay7SupplyId,
        orElse: () => SupplyKind.extraChance,
      );
      supplies[kind] = ((supplies[kind] ?? 0) +
              EconomyConfig.loginDay7SupplyCount)
          .clamp(0, kind.maxStock);
    }

    return progress.copyWith(
      coins: (progress.coins + preview.coins).clamp(0, 99999),
      supplies: supplies,
      loginLastClaimDayKey: today,
      loginCycleIndex: preview.dayIndex,
      loginStreak: preview.newStreak,
      loginFreezeCharges: preview.freezeRemaining.clamp(0, 99),
    );
  }

  static PlayerProgress? buyFreeze(PlayerProgress progress) {
    if (progress.coins < EconomyConfig.loginFreezePurchaseCost) return null;
    return progress.copyWith(
      coins: (progress.coins - EconomyConfig.loginFreezePurchaseCost)
          .clamp(0, 99999),
      loginFreezeCharges: (progress.loginFreezeCharges + 1).clamp(0, 99),
    );
  }
}
