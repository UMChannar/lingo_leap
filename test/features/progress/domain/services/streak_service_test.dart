import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';

void main() {
  const service = StreakService();

  group('recordDailyGoalMet', () {
    test('starts streak at 1 on first active day', () {
      final now = DateTime(2026, 3, 10, 14);
      final update = service.recordDailyGoalMet(
        currentStreak: 0,
        longestStreak: 0,
        lastActiveDate: null,
        freezes: 0,
        now: now,
      );
      expect(update.current, 1);
      expect(update.longest, 1);
      expect(update.lastActiveDate, '2026-03-10');
      expect(update.freezes, 0);
    });

    test('same day does not double-increment', () {
      final now = DateTime(2026, 3, 10, 18);
      final update = service.recordDailyGoalMet(
        currentStreak: 4,
        longestStreak: 4,
        lastActiveDate: '2026-03-10',
        freezes: 1,
        now: now,
      );
      expect(update.current, 4);
      expect(update.longest, 4);
      expect(update.freezes, 1);
    });

    test('consecutive day increments streak and updates longest', () {
      final now = DateTime(2026, 3, 11, 9);
      final update = service.recordDailyGoalMet(
        currentStreak: 4,
        longestStreak: 4,
        lastActiveDate: '2026-03-10',
        freezes: 0,
        now: now,
      );
      expect(update.current, 5);
      expect(update.longest, 5);
      expect(update.lastActiveDate, '2026-03-11');
    });

    test(
      'missing 1 day with a freeze consumes freeze and preserves streak',
      () {
        final now = DateTime(2026, 3, 12, 9);
        final update = service.recordDailyGoalMet(
          currentStreak: 6,
          longestStreak: 10,
          lastActiveDate: '2026-03-10',
          freezes: 1,
          now: now,
        );
        expect(update.current, 7);
        expect(update.longest, 10);
        expect(update.freezes, 0);
      },
    );

    test('missing 1 day without a freeze resets streak to 1', () {
      final now = DateTime(2026, 3, 12, 9);
      final update = service.recordDailyGoalMet(
        currentStreak: 6,
        longestStreak: 10,
        lastActiveDate: '2026-03-10',
        freezes: 0,
        now: now,
      );
      expect(update.current, 1);
      expect(update.longest, 10);
    });
  });

  group('effectiveStreak', () {
    test('returns 0 when gap exceeds 1 day without freeze', () {
      expect(
        service.effectiveStreak(
          currentStreak: 5,
          lastActiveDate: '2026-03-08',
          freezes: 0,
          now: DateTime(2026, 3, 10, 9),
        ),
        0,
      );
    });

    test('preserves streak when gap is 2 days and freeze is available', () {
      expect(
        service.effectiveStreak(
          currentStreak: 5,
          lastActiveDate: '2026-03-08',
          freezes: 1,
          now: DateTime(2026, 3, 10, 9),
        ),
        5,
      );
    });
  });
}
