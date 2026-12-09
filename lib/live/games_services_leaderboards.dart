import 'package:games_services/games_services.dart';

import '../models/game_models.dart';
import 'leaderboards.dart';
import 'pgs_ids.dart';

/// Play Games Services implementation (no-ops safely when unsigned / unconfigured).
class GamesServicesLeaderboards implements LeaderboardService {
  bool _signedIn = false;

  @override
  bool get isConfigured => true;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<bool> signIn() async {
    try {
      await GamesServices.signIn();
      _signedIn = true;
      return true;
    } catch (_) {
      _signedIn = false;
      return false;
    }
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }

  Future<void> _score(String id, int value) async {
    if (!_signedIn || value <= 0) return;
    try {
      await GamesServices.submitScore(
        score: Score(androidLeaderboardID: id, iOSLeaderboardID: id, value: value),
      );
    } catch (_) {}
  }

  @override
  Future<void> submitEndless(int score) =>
      _score(PgsIds.leaderboardEndless, score);

  @override
  Future<void> submitBlitz(int clears) =>
      _score(PgsIds.leaderboardBlitz, clears);

  @override
  Future<void> submitBossRush(int bestIndex) =>
      _score(PgsIds.leaderboardBossRush, bestIndex);

  @override
  Future<void> submitWeeklyGauntlet(int depth) =>
      _score(PgsIds.leaderboardWeeklyGauntlet, depth);

  @override
  Future<void> submitDaily(int score) =>
      _score(PgsIds.leaderboardDaily, score);

  @override
  Future<void> unlockAchievement(AchievementId id) async {
    if (!_signedIn) return;
    final achId = PgsIds.achievementFor(id);
    if (achId == null) return;
    try {
      await GamesServices.unlock(
        achievement: Achievement(
          androidID: achId,
          iOSID: achId,
          percentComplete: 100,
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> showLeaderboards() async {
    if (!_signedIn) {
      final ok = await signIn();
      if (!ok) return;
    }
    try {
      await GamesServices.showLeaderboards(
        androidLeaderboardID: PgsIds.leaderboardEndless,
        iOSLeaderboardID: PgsIds.leaderboardEndless,
      );
    } catch (_) {}
  }

  @override
  Future<void> showAchievements() async {
    if (!_signedIn) return;
    try {
      await GamesServices.showAchievements();
    } catch (_) {}
  }

  @override
  Future<void> syncFromProgress(PlayerProgress progress) async {
    if (!_signedIn) return;
    await submitEndless(progress.endlessBestScore);
    await submitBlitz(progress.blitzBestCount);
    await submitBossRush(progress.bossRushBest);
    await submitWeeklyGauntlet(progress.weeklyGauntletBestDepth);
    for (final id in progress.earnedAchievements) {
      await unlockAchievement(id);
    }
  }
}
