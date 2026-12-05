import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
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

      final supplies = <SupplyKind, int>{};
      for (final kind in SupplyKind.values) {
        final val = (supRaw[kind.id] as num?)?.toInt() ?? 0;
        supplies[kind] = val.clamp(0, kind.maxStock);
      }

      return PlayerProgress(
        highestUnlockedLevel:
            (decoded['highestUnlockedLevel'] as int?)?.clamp(1, 24) ?? 1,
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
    );
    await save(reset);
    return reset;
  }
}
