/// Timezone-safe calendar day helpers for streaks / missions / login.
///
/// All day keys are local-calendar `YYYY-MM-DD`. Comparisons tolerate clock
/// jitter: a "future" last-claim relative to now never destroys a streak.
class DayClock {
  DayClock._();

  /// Local calendar day key for [now] (defaults to DateTime.now()).
  static String dayKey([DateTime? now]) {
    final local = (now ?? DateTime.now()).toLocal();
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '${local.year}-$m-$d';
  }

  /// Monday-based ISO week key `YYYY-Www` in local time.
  static String weekKey([DateTime? now]) {
    final local = (now ?? DateTime.now()).toLocal();
    final monday = DateTime(local.year, local.month, local.day)
        .subtract(Duration(days: local.weekday - 1));
    final thursday = monday.add(const Duration(days: 3));
    final firstThursday = DateTime(thursday.year, 1, 4);
    final week1Monday = firstThursday
        .subtract(Duration(days: firstThursday.weekday - 1));
    final week =
        1 + monday.difference(week1Monday).inDays ~/ 7;
    final y = thursday.year;
    return '$y-W${week.toString().padLeft(2, '0')}';
  }

  static DateTime? parseDayKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Whole local calendar days from [fromKey] → [toKey].
  /// Negative if [toKey] is before [fromKey] (clock went backwards / future stamp).
  static int daysBetween(String fromKey, String toKey) {
    final a = parseDayKey(fromKey);
    final b = parseDayKey(toKey);
    if (a == null || b == null) return 999;
    return b.difference(a).inDays;
  }

  /// Whether [lastKey] and [todayKey] are the same local day.
  static bool isSameDay(String? lastKey, String todayKey) =>
      lastKey != null && lastKey == todayKey;

  /// Streak continuity check with freeze + jitter tolerance.
  ///
  /// Returns updated streak count and whether a freeze charge was consumed.
  static ({int streak, bool consumedFreeze}) continueStreak({
    required String? lastActiveDayKey,
    required String todayKey,
    required int currentStreak,
    required int freezeCharges,
  }) {
    if (lastActiveDayKey == null) {
      return (streak: 1, consumedFreeze: false);
    }
    final gap = daysBetween(lastActiveDayKey, todayKey);
    // Clock jitter / future stamp: treat as same day, keep streak.
    if (gap <= 0) {
      return (
        streak: currentStreak <= 0 ? 1 : currentStreak,
        consumedFreeze: false,
      );
    }
    if (gap == 1) {
      return (streak: currentStreak + 1, consumedFreeze: false);
    }
    if (gap == 2 && freezeCharges > 0) {
      return (streak: currentStreak + 1, consumedFreeze: true);
    }
    return (streak: 1, consumedFreeze: false);
  }
}
