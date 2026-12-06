import 'dart:math' as math;

typedef Sm2ReviewUpdate = ({
  double ease,
  int intervalDays,
  int repetitions,
  double strength,
  DateTime dueAt,
});

class Sm2Scheduler {
  const Sm2Scheduler();

  static const double minEase = 1.3;
  static const double defaultEase = 2.5;
  static const double minStrength = 0.1;
  static const double maxStrength = 1.0;

  Sm2ReviewUpdate schedule({
    required double currentEase,
    required int currentIntervalDays,
    required int currentRepetitions,
    required double currentStrength,
    required int quality,
    required DateTime now,
  }) {
    final q = quality.clamp(0, 5);
    if (q < 3) {
      final nextEase = math.max(minEase, currentEase - 0.2);
      final nextStrength = math.max(minStrength, currentStrength - 0.25);
      return (
        ease: _round2(nextEase),
        intervalDays: 1,
        repetitions: 0,
        strength: _round2(nextStrength),
        dueAt: now.add(const Duration(days: 1)),
      );
    }

    final nextReps = currentRepetitions + 1;
    final int nextInterval;
    if (nextReps == 1) {
      nextInterval = 1;
    } else if (nextReps == 2) {
      nextInterval = 6;
    } else {
      final base = currentIntervalDays <= 0 ? 1 : currentIntervalDays;
      nextInterval = math.max(1, (base * currentEase).round());
    }

    final delta = 0.1 - (5 - q) * (0.08 + (5 - q) * 0.02);
    final nextEase = math.max(minEase, currentEase + delta);
    final strengthGain = q >= 4 ? 0.25 : 0.15;
    final nextStrength = math.min(maxStrength, currentStrength + strengthGain);

    return (
      ease: _round2(nextEase),
      intervalDays: nextInterval,
      repetitions: nextReps,
      strength: _round2(nextStrength),
      dueAt: now.add(Duration(days: nextInterval)),
    );
  }

  double _round2(double value) => (value * 100).round() / 100;
}
