import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_models.dart';
import 'progress_codec.dart';

/// Persists player campaign stars, coins, supply boosts, endless records, and settings.
class ProgressRepository {
  static const String _keyProgress = 'splash_progress_v3';

  Future<PlayerProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyProgress);
    if (raw == null || raw.isEmpty) {
      final fresh = PlayerProgress.initial().copyWith(
        joinedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      await save(fresh);
      return fresh;
    }
    try {
      final decoded = ProgressCodec.tryDecode(raw);
      if (decoded == null) return PlayerProgress.initial();
      if (decoded.joinedAtMs == null) {
        final stamped = decoded.copyWith(
          joinedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
        await save(stamped);
        return stamped;
      }
      return decoded;
    } catch (_) {
      return PlayerProgress.initial();
    }
  }

  Future<void> save(PlayerProgress progress) async {
    final stamped = progress.updatedAtMs > 0
        ? progress
        : progress.copyWith(
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProgress, ProgressCodec.encode(stamped));
  }

  Future<PlayerProgress> resetStatsKeepSettings(PlayerProgress current) async {
    final reset = ProgressCodec.resetKeepSettings(current);
    await save(reset);
    return reset;
  }
}
