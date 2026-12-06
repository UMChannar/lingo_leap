import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/practice/domain/services/sm2_scheduler.dart';

void main() {
  const scheduler = Sm2Scheduler();
  final now = DateTime.utc(2026, 3, 10, 12);

  test('first successful review schedules 1 day and increases strength', () {
    final next = scheduler.schedule(
      currentEase: 2.5,
      currentIntervalDays: 1,
      currentRepetitions: 0,
      currentStrength: 0.25,
      quality: 5,
      now: now,
    );
    expect(next.repetitions, 1);
    expect(next.intervalDays, 1);
    expect(next.ease, 2.6);
    expect(next.strength, 0.5);
    expect(next.dueAt, now.add(const Duration(days: 1)));
  });

  test('second successful review schedules 6 days', () {
    final next = scheduler.schedule(
      currentEase: 2.6,
      currentIntervalDays: 1,
      currentRepetitions: 1,
      currentStrength: 0.5,
      quality: 4,
      now: now,
    );
    expect(next.repetitions, 2);
    expect(next.intervalDays, 6);
    expect(next.strength, 0.75);
    expect(next.dueAt, now.add(const Duration(days: 6)));
  });

  test('third+ review multiplies interval by ease factor', () {
    final next = scheduler.schedule(
      currentEase: 2.5,
      currentIntervalDays: 6,
      currentRepetitions: 2,
      currentStrength: 0.75,
      quality: 5,
      now: now,
    );
    expect(next.repetitions, 3);
    expect(next.intervalDays, 15);
    expect(next.strength, 1.0);
  });

  test(
    'quality < 3 resets repetitions to 0, interval to 1 and lowers strength',
    () {
      final next = scheduler.schedule(
        currentEase: 2.0,
        currentIntervalDays: 10,
        currentRepetitions: 3,
        currentStrength: 0.75,
        quality: 2,
        now: now,
      );
      expect(next.repetitions, 0);
      expect(next.intervalDays, 1);
      expect(next.ease, 1.8);
      expect(next.strength, 0.5);
    },
  );

  test(
    'ease never drops below minEase (1.3) and strength clamps to 0.1..1.0',
    () {
      final low = scheduler.schedule(
        currentEase: 1.35,
        currentIntervalDays: 1,
        currentRepetitions: 0,
        currentStrength: 0.15,
        quality: 0,
        now: now,
      );
      expect(low.ease, Sm2Scheduler.minEase);
      expect(low.strength, Sm2Scheduler.minStrength);
    },
  );
}
