import 'dart:convert';
import 'dart:math' as math;

import '../aim/aim_scheme.dart';
import '../data/levels.dart';
import '../models/game_models.dart';
import '../onboarding/onboarding_config.dart';
import '../theme/app_theme.dart';

/// Encode / decode / merge helpers for [PlayerProgress] JSON (v3).
class ProgressCodec {
  ProgressCodec._();

  /// Serializes progress to a JSON-compatible map (additive keys only).
  static Map<String, dynamic> toMap(PlayerProgress progress) {
    final legacy = legacyAimFlagsFor(progress.aimScheme);
    return {
      'highestUnlockedLevel': progress.highestUnlockedLevel,
      'starsByLevel': {
        for (final entry in progress.starsByLevel.entries)
          entry.key.toString(): entry.value,
      },
      'bestAccuracyByLevel': {
        for (final entry in progress.bestAccuracyByLevel.entries)
          entry.key.toString(): entry.value,
      },
      'endlessBestScore': progress.endlessBestScore,
      'endlessBestStreak': progress.endlessBestStreak,
      'totalFlushes': progress.totalFlushes,
      'coins': progress.coins,
      'supplies': {
        for (final entry in progress.supplies.entries)
          entry.key.id: entry.value,
      },
      'sfxEnabled': progress.sfxEnabled,
      'hapticsEnabled': progress.hapticsEnabled,
      'toggleFlowMode': progress.toggleFlowMode,
      'autoFlowOnAim': progress.autoFlowOnAim,
      'tiltToAim': progress.tiltToAim,
      'reducedMotion': progress.reducedMotion,
      'showTrajectoryHint': progress.showTrajectoryHint,
      'selectedTheme': progress.selectedTheme.id,
      'rememberLastAim': progress.rememberLastAim,
      'touchAnywhereAim': legacy.touchAnywhereAim,
      'pressureFlowEnabled': progress.pressureFlowEnabled,
      'autoAdvance': progress.autoAdvance,
      'dailyCompletedDate': progress.dailyCompletedDate,
      'blitzBestCount': progress.blitzBestCount,
      'equippedHat': progress.equippedHat.id,
      'equippedStream': progress.equippedStream.id,
      'equippedPet': progress.equippedPet.id,
      'unlockedHats': progress.unlockedHats.map((e) => e.id).toList(),
      'unlockedStreams': progress.unlockedStreams.map((e) => e.id).toList(),
      'unlockedPets': progress.unlockedPets.map((e) => e.id).toList(),
      'unlockedThemes': progress.unlockedThemes.map((e) => e.id).toList(),
      'earnedAchievements':
          progress.earnedAchievements.map((e) => e.id).toList(),
      'lastAimByLevel': {
        for (final e in progress.lastAimByLevel.entries)
          e.key.toString(): e.value,
      },
      'bestArcByLevel': {
        for (final e in progress.bestArcByLevel.entries)
          e.key.toString(): e.value,
      },
      'realClockSky': progress.realClockSky,
      'allowPortrait': progress.allowPortrait,
      'dailyStreakCount': progress.dailyStreakCount,
      'lastDailyStreakDate': progress.lastDailyStreakDate,
      'bossRushBest': progress.bossRushBest,
      'gauntletBestDepth': progress.gauntletBestDepth,
      'weeklyGauntletBestDepth': progress.weeklyGauntletBestDepth,
      'weeklyGauntletWeekKey': progress.weeklyGauntletWeekKey,
      'hitsByTarget': progress.hitsByTarget,
      'loadouts': progress.loadouts.map((l) => l.toJson()).toList(),
      'activeModifiers': progress.activeModifiers.map((m) => m.id).toList(),
      'joystickAim': legacy.joystickAim,
      'dailyScratchDate': progress.dailyScratchDate,
      'customStreamColorValue': progress.customStreamColorValue,
      'graphicsQuality': progress.graphicsQuality.id,
      'uiThemeMode': progress.uiThemeMode.id,
      'localeCode': progress.localeCode,
      'claimedChapterChests': progress.claimedChapterChests.toList(),
      'leftHanded': progress.leftHanded,
      'hudScale': progress.hudScale,
      'seenGadgetTips': progress.seenGadgetTips.toList(),
      'aimScheme': progress.aimScheme.id,
      'aimSnap': progress.aimSnap,
      'aimSensitivity': progress.aimSensitivity,
      'aimSmoothing': progress.aimSmoothing,
      'assistMode': progress.assistMode,
      'colorMode': progress.colorMode.id,
      'highContrastHud': progress.highContrastHud,
      'hapticIntensity': progress.hapticIntensity.id,
      'displayName': progress.displayName,
      'totalPlaySeconds': progress.totalPlaySeconds,
      'joinedAtMs': progress.joinedAtMs,
      'dailyHistory': progress.dailyHistory,
      'analyticsConsent': progress.analyticsConsent,
      'masterVolume': progress.masterVolume,
      'musicVolume': progress.musicVolume,
      'sfxVolume': progress.sfxVolume,
      'ambienceVolume': progress.ambienceVolume,
      'onboardingVersion': progress.onboardingVersion,
      'onboardingStep': progress.onboardingStep,
      'playerXp': progress.playerXp,
      'dailyMissionsJson': progress.dailyMissionsJson,
      'weeklyMissionsJson': progress.weeklyMissionsJson,
      'missionsDayKey': progress.missionsDayKey,
      'missionsWeekKey': progress.missionsWeekKey,
      'missionRerollDayKey': progress.missionRerollDayKey,
      'missionRerollSalt': progress.missionRerollSalt,
      'loginLastClaimDayKey': progress.loginLastClaimDayKey,
      'loginCycleIndex': progress.loginCycleIndex,
      'loginStreak': progress.loginStreak,
      'loginFreezeCharges': progress.loginFreezeCharges,
      'sideQuestMedals': progress.sideQuestMedals.toList(),
      'notificationsEnabled': progress.notificationsEnabled,
      'notificationHour': progress.notificationHour,
      'notificationMinute': progress.notificationMinute,
      'ghostTapesByLevel': {
        for (final e in progress.ghostTapesByLevel.entries)
          e.key.toString(): e.value,
      },
      'bestTimeByLevel': {
        for (final e in progress.bestTimeByLevel.entries)
          e.key.toString(): e.value,
      },
      'timeAttackMedalByLevel': {
        for (final e in progress.timeAttackMedalByLevel.entries)
          e.key.toString(): e.value,
      },
      'challengeHistoryJson': progress.challengeHistoryJson,
      'studioLevelsJson': progress.studioLevelsJson,
      'removeAds': progress.removeAds,
      'starterPackPurchased': progress.starterPackPurchased,
      'starterPackOfferedAtMs': progress.starterPackOfferedAtMs,
      'adSessionIndex': progress.adSessionIndex,
      'lastInterstitialAtMs': progress.lastInterstitialAtMs,
      'interstitialAdsToday': progress.interstitialAdsToday,
      'interstitialDayKey': progress.interstitialDayKey,
      'freeCoinsAdsToday': progress.freeCoinsAdsToday,
      'freeCoinsDayKey': progress.freeCoinsDayKey,
      'lastFreeCoinsAtMs': progress.lastFreeCoinsAtMs,
      'umpConsentStatus': progress.umpConsentStatus,
      'updatedAtMs': progress.updatedAtMs,
      'cloudBackupDismissed': progress.cloudBackupDismissed,
      'dailyBestScore': progress.dailyBestScore,
    };
  }

  /// Encodes progress as a JSON string for export / SharedPreferences.
  static String encode(PlayerProgress progress) =>
      jsonEncode(toMap(progress));

  /// Decodes a JSON string; returns null when invalid.
  static PlayerProgress? tryDecode(String raw) {
    if (raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return fromMap(decoded);
    } catch (_) {
      return null;
    }
  }

  /// Parses a progress map with safe defaults for missing keys.
  static PlayerProgress fromMap(Map<String, dynamic> decoded) {
    final starsRaw = (decoded['starsByLevel'] as Map<String, dynamic>?) ?? {};
    final accRaw =
        (decoded['bestAccuracyByLevel'] as Map<String, dynamic>?) ?? {};
    final supRaw = (decoded['supplies'] as Map<String, dynamic>?) ?? {};
    final lastAimRaw =
        (decoded['lastAimByLevel'] as Map<String, dynamic>?) ?? {};
    final bestArcRaw =
        (decoded['bestArcByLevel'] as Map<String, dynamic>?) ?? {};

    final supplies = <SupplyKind, int>{};
    for (final kind in SupplyKind.values) {
      final val = (supRaw[kind.id] as num?)?.toInt() ?? 0;
      supplies[kind] = val.clamp(0, kind.maxStock);
    }

    final unlockedHats = <CharacterHat>{CharacterHat.stageDefault};
    for (final id in (decoded['unlockedHats'] as List<dynamic>?) ?? []) {
      unlockedHats.add(CharacterHat.fromId(id as String?));
    }

    final unlockedStreams = <StreamStyle>{StreamStyle.classic};
    for (final id in (decoded['unlockedStreams'] as List<dynamic>?) ?? []) {
      unlockedStreams.add(StreamStyle.fromId(id as String?));
    }

    final unlockedPets = <CompanionPet>{CompanionPet.none};
    for (final id in (decoded['unlockedPets'] as List<dynamic>?) ?? []) {
      unlockedPets.add(CompanionPet.fromId(id as String?));
    }

    final unlockedThemes = <BathroomTheme>{
      BathroomTheme.autoChapter,
      BathroomTheme.sunnyLoft,
      BathroomTheme.zenSpa,
      BathroomTheme.retroDiner,
      BathroomTheme.midnightGlow,
    };
    for (final id in (decoded['unlockedThemes'] as List<dynamic>?) ?? []) {
      unlockedThemes.add(BathroomTheme.fromId(id as String?));
    }

    final earnedAchievements = <AchievementId>{};
    for (final id in (decoded['earnedAchievements'] as List<dynamic>?) ?? []) {
      final found = AchievementId.fromId(id as String?);
      if (found != null) earnedAchievements.add(found);
    }

    final activeModifiers = <ChallengeModifier>{};
    for (final id in (decoded['activeModifiers'] as List<dynamic>?) ?? []) {
      final found = ChallengeModifier.fromId(id as String?);
      if (found != null) activeModifiers.add(found);
    }

    final hitsRaw = (decoded['hitsByTarget'] as Map<String, dynamic>?) ?? {};
    final loadouts = <LoadoutPreset>[];
    for (final item in (decoded['loadouts'] as List<dynamic>?) ?? []) {
      final parsed = LoadoutPreset.fromJson(item);
      if (parsed != null) loadouts.add(parsed);
    }

    final joystickAim = (decoded['joystickAim'] as bool?) ?? false;
    final touchAnywhereAim = (decoded['touchAnywhereAim'] as bool?) ?? true;
    final aimScheme = migrateAimScheme(
      hasExistingSave: true,
      storedAimSchemeId: decoded['aimScheme'] as String?,
      joystickAim: joystickAim,
      touchAnywhereAim: touchAnywhereAim,
    );
    final legacy = legacyAimFlagsFor(aimScheme);

    final historyRaw = (decoded['dailyHistory'] as List<dynamic>?) ?? [];
    final dailyHistory = <String>[
      for (final e in historyRaw)
        if (e is String && e.isNotEmpty) e,
    ];
    if (dailyHistory.length > PlayerProgress.dailyHistoryCap) {
      dailyHistory.removeRange(
        0,
        dailyHistory.length - PlayerProgress.dailyHistoryCap,
      );
    }

    return PlayerProgress(
      highestUnlockedLevel:
          (decoded['highestUnlockedLevel'] as int?)?.clamp(
                1,
                LevelCatalog.allCampaignAndPuzzles.length,
              ) ??
              1,
      starsByLevel: {
        for (final entry in starsRaw.entries)
          if (int.tryParse(entry.key) != null)
            int.parse(entry.key): (entry.value as num).toInt().clamp(0, 3),
      },
      bestAccuracyByLevel: {
        for (final entry in accRaw.entries)
          if (int.tryParse(entry.key) != null)
            int.parse(entry.key):
                (entry.value as num).toDouble().clamp(0.0, 1.0),
      },
      endlessBestScore: (decoded['endlessBestScore'] as int?) ?? 0,
      endlessBestStreak: (decoded['endlessBestStreak'] as int?) ?? 0,
      totalFlushes: (decoded['totalFlushes'] as int?) ?? 0,
      coins: ((decoded['coins'] as int?) ?? 30).clamp(0, 99999),
      supplies: supplies,
      sfxEnabled: (decoded['sfxEnabled'] as bool?) ?? true,
      hapticsEnabled: (decoded['hapticsEnabled'] as bool?) ?? true,
      toggleFlowMode: (decoded['toggleFlowMode'] as bool?) ?? false,
      autoFlowOnAim: (decoded['autoFlowOnAim'] as bool?) ?? false,
      tiltToAim: (decoded['tiltToAim'] as bool?) ?? false,
      reducedMotion: (decoded['reducedMotion'] as bool?) ?? false,
      showTrajectoryHint: (decoded['showTrajectoryHint'] as bool?) ?? false,
      selectedTheme: BathroomTheme.fromId(decoded['selectedTheme'] as String?),
      rememberLastAim: (decoded['rememberLastAim'] as bool?) ?? true,
      touchAnywhereAim: legacy.touchAnywhereAim,
      pressureFlowEnabled: (decoded['pressureFlowEnabled'] as bool?) ?? true,
      autoAdvance: (decoded['autoAdvance'] as bool?) ?? false,
      dailyCompletedDate: decoded['dailyCompletedDate'] as String?,
      blitzBestCount: (decoded['blitzBestCount'] as int?) ?? 0,
      equippedHat: CharacterHat.fromId(decoded['equippedHat'] as String?),
      equippedStream: StreamStyle.fromId(decoded['equippedStream'] as String?),
      equippedPet: CompanionPet.fromId(decoded['equippedPet'] as String?),
      unlockedHats: unlockedHats,
      unlockedStreams: unlockedStreams,
      unlockedPets: unlockedPets,
      unlockedThemes: unlockedThemes,
      earnedAchievements: earnedAchievements,
      lastAimByLevel: {
        for (final entry in lastAimRaw.entries)
          if (int.tryParse(entry.key) != null && entry.value is List)
            int.parse(entry.key): (entry.value as List)
                .map((v) => (v as num).toDouble())
                .toList(),
      },
      bestArcByLevel: {
        for (final entry in bestArcRaw.entries)
          if (int.tryParse(entry.key) != null && entry.value is List)
            int.parse(entry.key): (entry.value as List)
                .whereType<List>()
                .map(
                  (pt) => pt.map((v) => (v as num).toDouble()).toList(),
                )
                .toList(),
      },
      realClockSky: (decoded['realClockSky'] as bool?) ?? false,
      allowPortrait: (decoded['allowPortrait'] as bool?) ?? false,
      dailyStreakCount: (decoded['dailyStreakCount'] as int?) ?? 0,
      lastDailyStreakDate: decoded['lastDailyStreakDate'] as String?,
      bossRushBest: (decoded['bossRushBest'] as int?) ?? 0,
      gauntletBestDepth: (decoded['gauntletBestDepth'] as int?) ?? 0,
      weeklyGauntletBestDepth:
          (decoded['weeklyGauntletBestDepth'] as int?) ?? 0,
      weeklyGauntletWeekKey: decoded['weeklyGauntletWeekKey'] as String?,
      hitsByTarget: {
        for (final e in hitsRaw.entries) e.key: (e.value as num).toInt(),
      },
      loadouts: loadouts,
      activeModifiers: activeModifiers,
      joystickAim: legacy.joystickAim,
      dailyScratchDate: decoded['dailyScratchDate'] as String?,
      customStreamColorValue:
          (decoded['customStreamColorValue'] as int?) ?? 0xFF38BDF8,
      graphicsQuality:
          GraphicsQuality.fromId(decoded['graphicsQuality'] as String?),
      uiThemeMode: AppUiThemeMode.fromId(decoded['uiThemeMode'] as String?),
      localeCode: decoded['localeCode'] as String?,
      claimedChapterChests: {
        for (final id
            in (decoded['claimedChapterChests'] as List<dynamic>?) ?? [])
          id as String,
      },
      leftHanded: (decoded['leftHanded'] as bool?) ?? false,
      hudScale: ((decoded['hudScale'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.8, 1.3),
      seenGadgetTips: {
        for (final id in (decoded['seenGadgetTips'] as List<dynamic>?) ?? [])
          id as String,
      },
      aimScheme: aimScheme,
      aimSnap: (decoded['aimSnap'] as bool?) ?? true,
      aimSensitivity: ((decoded['aimSensitivity'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.5, 2.0),
      aimSmoothing: ((decoded['aimSmoothing'] as num?)?.toDouble() ?? 0.35)
          .clamp(0.0, 1.0),
      assistMode: (decoded['assistMode'] as bool?) ?? false,
      colorMode: ColorMode.fromId(decoded['colorMode'] as String?),
      highContrastHud: (decoded['highContrastHud'] as bool?) ?? false,
      hapticIntensity: decoded['hapticIntensity'] != null
          ? HapticIntensity.fromId(decoded['hapticIntensity'] as String?)
          : ((decoded['hapticsEnabled'] as bool?) ?? true)
              ? HapticIntensity.normal
              : HapticIntensity.off,
      displayName: PlayerProgress.sanitizeDisplayName(
        (decoded['displayName'] as String?) ?? 'Player',
      ),
      totalPlaySeconds:
          ((decoded['totalPlaySeconds'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      joinedAtMs: (decoded['joinedAtMs'] as num?)?.toInt(),
      dailyHistory: dailyHistory,
      analyticsConsent: (decoded['analyticsConsent'] as bool?) ?? false,
      masterVolume: ((decoded['masterVolume'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.0, 1.0),
      musicVolume: ((decoded['musicVolume'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.0, 1.0),
      sfxVolume:
          ((decoded['sfxVolume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      ambienceVolume: ((decoded['ambienceVolume'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.0, 1.0),
      // Missing key ⇒ existing save → treat as already onboarded.
      onboardingVersion: decoded.containsKey('onboardingVersion')
          ? ((decoded['onboardingVersion'] as num?)?.toInt() ?? 0)
          : OnboardingConfig.currentVersion,
      onboardingStep: ((decoded['onboardingStep'] as num?)?.toInt() ?? 0)
          .clamp(0, 32),
      playerXp: ((decoded['playerXp'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      dailyMissionsJson: _missionMaps(decoded['dailyMissionsJson']),
      weeklyMissionsJson: _missionMaps(decoded['weeklyMissionsJson']),
      missionsDayKey: decoded['missionsDayKey'] as String?,
      missionsWeekKey: decoded['missionsWeekKey'] as String?,
      missionRerollDayKey: decoded['missionRerollDayKey'] as String?,
      missionRerollSalt:
          ((decoded['missionRerollSalt'] as num?)?.toInt() ?? 0).clamp(0, 999999),
      loginLastClaimDayKey: decoded['loginLastClaimDayKey'] as String?,
      loginCycleIndex:
          ((decoded['loginCycleIndex'] as num?)?.toInt() ?? 0).clamp(0, 6),
      loginStreak: ((decoded['loginStreak'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      loginFreezeCharges:
          ((decoded['loginFreezeCharges'] as num?)?.toInt() ?? 0).clamp(0, 99),
      sideQuestMedals: {
        for (final id
            in (decoded['sideQuestMedals'] as List<dynamic>?) ?? const [])
          id as String,
      },
      notificationsEnabled: (decoded['notificationsEnabled'] as bool?) ?? false,
      notificationHour:
          ((decoded['notificationHour'] as num?)?.toInt() ?? 18).clamp(0, 23),
      notificationMinute:
          ((decoded['notificationMinute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      ghostTapesByLevel: {
        for (final entry
            in ((decoded['ghostTapesByLevel'] as Map<String, dynamic>?) ?? {})
                .entries)
          if (int.tryParse(entry.key) != null && entry.value is String)
            int.parse(entry.key): entry.value as String,
      },
      bestTimeByLevel: {
        for (final entry
            in ((decoded['bestTimeByLevel'] as Map<String, dynamic>?) ?? {})
                .entries)
          if (int.tryParse(entry.key) != null)
            int.parse(entry.key):
                (entry.value as num).toDouble().clamp(0.0, 600.0),
      },
      timeAttackMedalByLevel: {
        for (final entry in ((decoded['timeAttackMedalByLevel']
                    as Map<String, dynamic>?) ??
                {})
            .entries)
          if (int.tryParse(entry.key) != null)
            int.parse(entry.key): (entry.value as num).toInt().clamp(0, 3),
      },
      challengeHistoryJson: _missionMaps(decoded['challengeHistoryJson']),
      studioLevelsJson: _missionMaps(decoded['studioLevelsJson']).take(30).toList(),
      removeAds: (decoded['removeAds'] as bool?) ?? false,
      starterPackPurchased: (decoded['starterPackPurchased'] as bool?) ?? false,
      starterPackOfferedAtMs: (decoded['starterPackOfferedAtMs'] as num?)?.toInt(),
      adSessionIndex:
          ((decoded['adSessionIndex'] as num?)?.toInt() ?? 0).clamp(0, 999999),
      lastInterstitialAtMs:
          ((decoded['lastInterstitialAtMs'] as num?)?.toInt() ?? 0)
              .clamp(0, 4102444800000),
      interstitialAdsToday:
          ((decoded['interstitialAdsToday'] as num?)?.toInt() ?? 0).clamp(0, 99),
      interstitialDayKey: decoded['interstitialDayKey'] as String?,
      freeCoinsAdsToday:
          ((decoded['freeCoinsAdsToday'] as num?)?.toInt() ?? 0).clamp(0, 99),
      freeCoinsDayKey: decoded['freeCoinsDayKey'] as String?,
      lastFreeCoinsAtMs:
          ((decoded['lastFreeCoinsAtMs'] as num?)?.toInt() ?? 0)
              .clamp(0, 4102444800000),
      umpConsentStatus: (decoded['umpConsentStatus'] as String?) ?? 'unknown',
      updatedAtMs: ((decoded['updatedAtMs'] as num?)?.toInt() ?? 0)
          .clamp(0, 4102444800000),
      cloudBackupDismissed:
          (decoded['cloudBackupDismissed'] as bool?) ?? false,
      dailyBestScore:
          ((decoded['dailyBestScore'] as num?)?.toInt() ?? 0).clamp(0, 999999999),
    );
  }

  static List<Map<String, dynamic>> _missionMaps(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  /// Merges imported [incoming] into [current] (max records, union unlocks).
  static PlayerProgress merge(PlayerProgress current, PlayerProgress incoming) {
    final stars = <int, int>{...current.starsByLevel};
    for (final e in incoming.starsByLevel.entries) {
      stars[e.key] = math.max(stars[e.key] ?? 0, e.value);
    }
    final accuracy = <int, double>{...current.bestAccuracyByLevel};
    for (final e in incoming.bestAccuracyByLevel.entries) {
      accuracy[e.key] = math.max(accuracy[e.key] ?? 0.0, e.value);
    }
    final hits = <String, int>{...current.hitsByTarget};
    for (final e in incoming.hitsByTarget.entries) {
      hits[e.key] = math.max(hits[e.key] ?? 0, e.value);
    }
    final supplies = <SupplyKind, int>{};
    for (final kind in SupplyKind.values) {
      supplies[kind] = math
          .max(current.stockOf(kind), incoming.stockOf(kind))
          .clamp(0, kind.maxStock);
    }
    final history = <String>{
      ...current.dailyHistory,
      ...incoming.dailyHistory,
    }.toList()
      ..sort();
    if (history.length > PlayerProgress.dailyHistoryCap) {
      history.removeRange(0, history.length - PlayerProgress.dailyHistoryCap);
    }

    final joinedCandidates = [
      if (current.joinedAtMs != null) current.joinedAtMs!,
      if (incoming.joinedAtMs != null) incoming.joinedAtMs!,
    ];

    return current.copyWith(
      highestUnlockedLevel: math.max(
        current.highestUnlockedLevel,
        incoming.highestUnlockedLevel,
      ),
      starsByLevel: stars,
      bestAccuracyByLevel: accuracy,
      endlessBestScore:
          math.max(current.endlessBestScore, incoming.endlessBestScore),
      endlessBestStreak:
          math.max(current.endlessBestStreak, incoming.endlessBestStreak),
      totalFlushes: math.max(current.totalFlushes, incoming.totalFlushes),
      coins: math.max(current.coins, incoming.coins).clamp(0, 99999),
      supplies: supplies,
      blitzBestCount: math.max(current.blitzBestCount, incoming.blitzBestCount),
      unlockedHats: {...current.unlockedHats, ...incoming.unlockedHats},
      unlockedStreams: {
        ...current.unlockedStreams,
        ...incoming.unlockedStreams,
      },
      unlockedPets: {...current.unlockedPets, ...incoming.unlockedPets},
      unlockedThemes: {...current.unlockedThemes, ...incoming.unlockedThemes},
      earnedAchievements: {
        ...current.earnedAchievements,
        ...incoming.earnedAchievements,
      },
      dailyStreakCount:
          math.max(current.dailyStreakCount, incoming.dailyStreakCount),
      bossRushBest: math.max(current.bossRushBest, incoming.bossRushBest),
      gauntletBestDepth:
          math.max(current.gauntletBestDepth, incoming.gauntletBestDepth),
      weeklyGauntletBestDepth: () {
        final sameWeek = current.weeklyGauntletWeekKey != null &&
            current.weeklyGauntletWeekKey == incoming.weeklyGauntletWeekKey;
        if (sameWeek) {
          return math.max(
            current.weeklyGauntletBestDepth,
            incoming.weeklyGauntletBestDepth,
          );
        }
        // Prefer the record that matches the newer week key when present.
        if (incoming.weeklyGauntletWeekKey != null &&
            incoming.weeklyGauntletWeekKey != current.weeklyGauntletWeekKey) {
          return incoming.weeklyGauntletBestDepth;
        }
        return current.weeklyGauntletBestDepth;
      }(),
      weeklyGauntletWeekKey:
          incoming.weeklyGauntletWeekKey ?? current.weeklyGauntletWeekKey,
      hitsByTarget: hits,
      claimedChapterChests: {
        ...current.claimedChapterChests,
        ...incoming.claimedChapterChests,
      },
      totalPlaySeconds:
          math.max(current.totalPlaySeconds, incoming.totalPlaySeconds),
      dailyHistory: history,
      joinedAtMs: joinedCandidates.isEmpty
          ? current.joinedAtMs
          : joinedCandidates.reduce(math.min),
      displayName: current.displayName == 'Player' &&
              incoming.displayName != 'Player'
          ? incoming.displayName
          : current.displayName,
      playerXp: math.max(current.playerXp, incoming.playerXp),
      sideQuestMedals: {
        ...current.sideQuestMedals,
        ...incoming.sideQuestMedals,
      },
      loginStreak: math.max(current.loginStreak, incoming.loginStreak),
      loginFreezeCharges:
          math.max(current.loginFreezeCharges, incoming.loginFreezeCharges),
      ghostTapesByLevel: {
        ...incoming.ghostTapesByLevel,
        ...current.ghostTapesByLevel,
      },
      bestTimeByLevel: () {
        final m = <int, double>{...current.bestTimeByLevel};
        for (final e in incoming.bestTimeByLevel.entries) {
          final cur = m[e.key];
          m[e.key] = cur == null ? e.value : math.min(cur, e.value);
        }
        return m;
      }(),
      timeAttackMedalByLevel: () {
        final m = <int, int>{...current.timeAttackMedalByLevel};
        for (final e in incoming.timeAttackMedalByLevel.entries) {
          m[e.key] = math.max(m[e.key] ?? 0, e.value);
        }
        return m;
      }(),
      challengeHistoryJson: [
        ...current.challengeHistoryJson,
        ...incoming.challengeHistoryJson,
      ].take(20).toList(),
      studioLevelsJson: [
        ...incoming.studioLevelsJson,
        ...current.studioLevelsJson,
      ].take(30).toList(),
      removeAds: current.removeAds || incoming.removeAds,
      starterPackPurchased:
          current.starterPackPurchased || incoming.starterPackPurchased,
      starterPackOfferedAtMs:
          current.starterPackOfferedAtMs ?? incoming.starterPackOfferedAtMs,
      adSessionIndex: math.max(current.adSessionIndex, incoming.adSessionIndex),
    );
  }

  /// Settings retained when stats are reset.
  static PlayerProgress resetKeepSettings(PlayerProgress current) {
    return PlayerProgress.initial().copyWith(
      sfxEnabled: current.sfxEnabled,
      hapticsEnabled: current.hapticsEnabled,
      toggleFlowMode: current.toggleFlowMode,
      autoFlowOnAim: current.autoFlowOnAim,
      tiltToAim: current.tiltToAim,
      reducedMotion: current.reducedMotion,
      showTrajectoryHint: current.showTrajectoryHint,
      selectedTheme: current.selectedTheme,
      rememberLastAim: current.rememberLastAim,
      touchAnywhereAim: current.touchAnywhereAim,
      pressureFlowEnabled: current.pressureFlowEnabled,
      autoAdvance: current.autoAdvance,
      realClockSky: current.realClockSky,
      allowPortrait: current.allowPortrait,
      joystickAim: current.joystickAim,
      customStreamColorValue: current.customStreamColorValue,
      graphicsQuality: current.graphicsQuality,
      uiThemeMode: current.uiThemeMode,
      localeCode: current.localeCode,
      leftHanded: current.leftHanded,
      hudScale: current.hudScale,
      seenGadgetTips: current.seenGadgetTips,
      aimScheme: current.aimScheme,
      aimSnap: current.aimSnap,
      aimSensitivity: current.aimSensitivity,
      aimSmoothing: current.aimSmoothing,
      assistMode: current.assistMode,
      colorMode: current.colorMode,
      highContrastHud: current.highContrastHud,
      hapticIntensity: current.hapticIntensity,
      displayName: current.displayName,
      joinedAtMs: current.joinedAtMs,
      analyticsConsent: current.analyticsConsent,
      masterVolume: current.masterVolume,
      musicVolume: current.musicVolume,
      sfxVolume: current.sfxVolume,
      ambienceVolume: current.ambienceVolume,
      onboardingVersion: current.onboardingVersion,
      onboardingStep: current.onboardingStep,
      notificationsEnabled: current.notificationsEnabled,
      notificationHour: current.notificationHour,
      notificationMinute: current.notificationMinute,
      removeAds: current.removeAds,
      starterPackPurchased: current.starterPackPurchased,
      umpConsentStatus: current.umpConsentStatus,
      cloudBackupDismissed: current.cloudBackupDismissed,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
