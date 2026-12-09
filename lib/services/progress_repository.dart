import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../aim/aim_scheme.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Persists player campaign stars, coins, supply boosts, endless records, and settings.
class ProgressRepository {
  static const String _keyProgress = 'splash_progress_v3';

  Future<PlayerProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyProgress);
    if (raw == null || raw.isEmpty) {
      return PlayerProgress.initial();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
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
      for (final id
          in (decoded['earnedAchievements'] as List<dynamic>?) ?? []) {
        final found = AchievementId.fromId(id as String?);
        if (found != null) earnedAchievements.add(found);
      }

      final activeModifiers = <ChallengeModifier>{};
      for (final id in (decoded['activeModifiers'] as List<dynamic>?) ?? []) {
        final found = ChallengeModifier.fromId(id as String?);
        if (found != null) activeModifiers.add(found);
      }

      final hitsRaw =
          (decoded['hitsByTarget'] as Map<String, dynamic>?) ?? {};
      final loadouts = <LoadoutPreset>[];
      for (final item in (decoded['loadouts'] as List<dynamic>?) ?? []) {
        final parsed = LoadoutPreset.fromJson(item);
        if (parsed != null) loadouts.add(parsed);
      }

      final joystickAim = (decoded['joystickAim'] as bool?) ?? false;
      final touchAnywhereAim =
          (decoded['touchAnywhereAim'] as bool?) ?? true;
      final aimScheme = migrateAimScheme(
        hasExistingSave: true,
        storedAimSchemeId: decoded['aimScheme'] as String?,
        joystickAim: joystickAim,
        touchAnywhereAim: touchAnywhereAim,
      );
      final legacy = legacyAimFlagsFor(aimScheme);

      return PlayerProgress(
        highestUnlockedLevel:
            (decoded['highestUnlockedLevel'] as int?)?.clamp(1, 36) ?? 1,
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
          for (final id
              in (decoded['seenGadgetTips'] as List<dynamic>?) ?? [])
            id as String,
        },
        aimScheme: aimScheme,
        aimSnap: (decoded['aimSnap'] as bool?) ?? true,
        aimSensitivity:
            ((decoded['aimSensitivity'] as num?)?.toDouble() ?? 1.0)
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
      );
    } catch (_) {
      return PlayerProgress.initial();
    }
  }

  Future<void> save(PlayerProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode({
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
      'touchAnywhereAim': legacyAimFlagsFor(progress.aimScheme).touchAnywhereAim,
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
      'hitsByTarget': progress.hitsByTarget,
      'loadouts': progress.loadouts.map((l) => l.toJson()).toList(),
      'activeModifiers': progress.activeModifiers.map((m) => m.id).toList(),
      'joystickAim': legacyAimFlagsFor(progress.aimScheme).joystickAim,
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
    });
    await prefs.setString(_keyProgress, payload);
  }

  Future<PlayerProgress> resetStatsKeepSettings(PlayerProgress current) async {
    final reset = PlayerProgress.initial().copyWith(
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
    );
    await save(reset);
    return reset;
  }
}
