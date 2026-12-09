import '../models/game_models.dart';
import 'pgs_ids.dart';

/// Google Play Games (or no-op) leaderboards + achievements.
abstract class LeaderboardService {
  bool get isConfigured;
  bool get isSignedIn;

  Future<bool> signIn();
  Future<void> signOut();
  Future<void> submitEndless(int score);
  Future<void> submitBlitz(int clears);
  Future<void> submitBossRush(int bestIndex);
  Future<void> submitWeeklyGauntlet(int depth);
  Future<void> submitDaily(int score);
  Future<void> unlockAchievement(AchievementId id);
  Future<void> showLeaderboards();
  Future<void> showAchievements();
  Future<void> syncFromProgress(PlayerProgress progress);
}

class NoOpLeaderboardService implements LeaderboardService {
  @override
  bool get isConfigured => false;

  @override
  bool get isSignedIn => false;

  @override
  Future<bool> signIn() async => false;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> submitEndless(int score) async {}

  @override
  Future<void> submitBlitz(int clears) async {}

  @override
  Future<void> submitBossRush(int bestIndex) async {}

  @override
  Future<void> submitWeeklyGauntlet(int depth) async {}

  @override
  Future<void> submitDaily(int score) async {}

  @override
  Future<void> unlockAchievement(AchievementId id) async {}

  @override
  Future<void> showLeaderboards() async {}

  @override
  Future<void> showAchievements() async {}

  @override
  Future<void> syncFromProgress(PlayerProgress progress) async {}
}

/// In-memory fake for tests.
class FakeLeaderboardService implements LeaderboardService {
  bool signedIn = false;
  final List<String> submissions = [];
  final Set<AchievementId> unlocked = {};

  @override
  bool get isConfigured => true;

  @override
  bool get isSignedIn => signedIn;

  @override
  Future<bool> signIn() async {
    signedIn = true;
    return true;
  }

  @override
  Future<void> signOut() async => signedIn = false;

  @override
  Future<void> submitEndless(int score) async {
    submissions.add('${PgsIds.leaderboardEndless}:$score');
  }

  @override
  Future<void> submitBlitz(int clears) async {
    submissions.add('${PgsIds.leaderboardBlitz}:$clears');
  }

  @override
  Future<void> submitBossRush(int bestIndex) async {
    submissions.add('${PgsIds.leaderboardBossRush}:$bestIndex');
  }

  @override
  Future<void> submitWeeklyGauntlet(int depth) async {
    submissions.add('${PgsIds.leaderboardWeeklyGauntlet}:$depth');
  }

  @override
  Future<void> submitDaily(int score) async {
    submissions.add('${PgsIds.leaderboardDaily}:$score');
  }

  @override
  Future<void> unlockAchievement(AchievementId id) async {
    unlocked.add(id);
  }

  @override
  Future<void> showLeaderboards() async {}

  @override
  Future<void> showAchievements() async {}

  @override
  Future<void> syncFromProgress(PlayerProgress progress) async {
    if (!signedIn) return;
    await submitEndless(progress.endlessBestScore);
    await submitBlitz(progress.blitzBestCount);
    await submitBossRush(progress.bossRushBest);
    await submitWeeklyGauntlet(progress.weeklyGauntletBestDepth);
    for (final id in progress.earnedAchievements) {
      await unlockAchievement(id);
    }
  }
}
