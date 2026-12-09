import '../data/economy_config.dart';

/// Player level / XP math. Level N→N+1 costs [EconomyConfig.xpBase] + [EconomyConfig.xpPerLevel]*N.
class XpCurve {
  XpCurve._();

  /// XP required to advance from [level] to [level]+1.
  static int xpToAdvance(int level) {
    final n = level < 1 ? 1 : level;
    return EconomyConfig.xpBase + EconomyConfig.xpPerLevel * n;
  }

  /// Cumulative XP required to *reach* [level] (level 1 = 0).
  static int totalXpForLevel(int level) {
    if (level <= 1) return 0;
    var sum = 0;
    for (var i = 1; i < level; i++) {
      sum += xpToAdvance(i);
    }
    return sum;
  }

  /// Derive level from lifetime [totalXp] (minimum 1).
  static int levelFromXp(int totalXp) {
    var xp = totalXp < 0 ? 0 : totalXp;
    var level = 1;
    while (level < EconomyConfig.xpLevelCap) {
      final need = xpToAdvance(level);
      if (xp < need) break;
      xp -= need;
      level++;
    }
    return level;
  }

  /// Progress 0–1 within the current level band.
  static double progressInLevel(int totalXp) {
    final level = levelFromXp(totalXp);
    final into = totalXp - totalXpForLevel(level);
    final need = xpToAdvance(level);
    if (need <= 0) return 1.0;
    return (into / need).clamp(0.0, 1.0);
  }

  /// XP remaining until next level.
  static int xpRemaining(int totalXp) {
    final level = levelFromXp(totalXp);
    final into = totalXp - totalXpForLevel(level);
    return (xpToAdvance(level) - into).clamp(0, 1 << 30);
  }

  /// Levels crossed when going from [beforeXp] to [afterXp].
  static List<int> levelsGained(int beforeXp, int afterXp) {
    final a = levelFromXp(beforeXp);
    final b = levelFromXp(afterXp);
    if (b <= a) return const [];
    return [for (var l = a + 1; l <= b; l++) l];
  }
}
