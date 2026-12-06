typedef HeartsSnapshot = ({int hearts, DateTime? lastRegenAt});

class HeartsCalculator {
  const HeartsCalculator();

  static const int maxHearts = 5;
  static const Duration regenInterval = Duration(hours: 4);
  static const int refillCostGems = 50;

  HeartsSnapshot heartsAt({
    required int storedHearts,
    required DateTime? lastRegenAt,
    required DateTime now,
  }) {
    final clamped = storedHearts.clamp(0, maxHearts);
    if (clamped >= maxHearts) {
      return (hearts: maxHearts, lastRegenAt: null);
    }
    if (lastRegenAt == null) {
      return (hearts: clamped, lastRegenAt: now);
    }
    final elapsed = now.difference(lastRegenAt);
    if (elapsed.isNegative || elapsed < regenInterval) {
      return (hearts: clamped, lastRegenAt: lastRegenAt);
    }
    final intervals = elapsed.inMilliseconds ~/ regenInterval.inMilliseconds;
    final regained = (clamped + intervals).clamp(0, maxHearts);
    if (regained >= maxHearts) {
      return (hearts: maxHearts, lastRegenAt: null);
    }
    final advanced = lastRegenAt.add(
      Duration(milliseconds: intervals * regenInterval.inMilliseconds),
    );
    return (hearts: regained, lastRegenAt: advanced);
  }

  HeartsSnapshot loseOne({
    required int storedHearts,
    required DateTime? lastRegenAt,
    required DateTime now,
  }) {
    final current = heartsAt(
      storedHearts: storedHearts,
      lastRegenAt: lastRegenAt,
      now: now,
    );
    if (current.hearts <= 0) {
      return (hearts: 0, lastRegenAt: current.lastRegenAt ?? now);
    }
    final nextHearts = current.hearts - 1;
    return (hearts: nextHearts, lastRegenAt: current.lastRegenAt ?? now);
  }

  Duration? nextRegenIn({
    required int hearts,
    required DateTime? lastRegenAt,
    required DateTime now,
  }) {
    final current = heartsAt(
      storedHearts: hearts,
      lastRegenAt: lastRegenAt,
      now: now,
    );
    if (current.hearts >= maxHearts || current.lastRegenAt == null) {
      return null;
    }
    final nextAt = current.lastRegenAt!.add(regenInterval);
    final remaining = nextAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }
}
