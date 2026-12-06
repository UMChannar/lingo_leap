typedef StreakUpdate = ({
  int current,
  int longest,
  String lastActiveDate,
  int freezes,
});

class StreakService {
  const StreakService();

  static const int freezeCostGems = 30;
  static const int maxFreezes = 2;

  String localDateKey(DateTime dateTime) {
    final local = dateTime.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime? parseDateKey(String? key) {
    if (key == null || key.length != 10) return null;
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  int _daysBetween(DateTime fromDate, DateTime toDate) {
    final a = DateTime.utc(fromDate.year, fromDate.month, fromDate.day);
    final b = DateTime.utc(toDate.year, toDate.month, toDate.day);
    return b.difference(a).inDays;
  }

  int effectiveStreak({
    required int currentStreak,
    required String? lastActiveDate,
    required int freezes,
    required DateTime now,
  }) {
    if (currentStreak <= 0) return 0;
    final last = parseDateKey(lastActiveDate);
    if (last == null) return 0;
    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final gap = _daysBetween(last, today);
    if (gap <= 1) return currentStreak;
    if (gap == 2 && freezes > 0) return currentStreak;
    return 0;
  }

  StreakUpdate recordDailyGoalMet({
    required int currentStreak,
    required int longestStreak,
    required String? lastActiveDate,
    required int freezes,
    required DateTime now,
  }) {
    final localNow = now.toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final todayKey = localDateKey(now);
    final last = parseDateKey(lastActiveDate);

    if (last == null) {
      final next = 1;
      return (
        current: next,
        longest: next > longestStreak ? next : longestStreak,
        lastActiveDate: todayKey,
        freezes: freezes,
      );
    }

    final gap = _daysBetween(last, today);
    if (gap <= 0) {
      final safeCurrent = currentStreak <= 0 ? 1 : currentStreak;
      return (
        current: safeCurrent,
        longest: safeCurrent > longestStreak ? safeCurrent : longestStreak,
        lastActiveDate: todayKey,
        freezes: freezes,
      );
    }

    if (gap == 1) {
      final next = currentStreak + 1;
      return (
        current: next,
        longest: next > longestStreak ? next : longestStreak,
        lastActiveDate: todayKey,
        freezes: freezes,
      );
    }

    if (gap == 2 && freezes > 0) {
      final next = currentStreak + 1;
      return (
        current: next,
        longest: next > longestStreak ? next : longestStreak,
        lastActiveDate: todayKey,
        freezes: freezes - 1,
      );
    }

    final next = 1;
    return (
      current: next,
      longest: next > longestStreak ? next : longestStreak,
      lastActiveDate: todayKey,
      freezes: freezes,
    );
  }
}
