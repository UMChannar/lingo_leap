import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';

void main() {
  const calculator = HeartsCalculator();
  final base = DateTime.utc(2026, 3, 1, 10);

  group('heartsAt', () {
    test('returns max hearts and clears regen timestamp when full', () {
      final result = calculator.heartsAt(
        storedHearts: 5,
        lastRegenAt: base,
        now: base.add(const Duration(hours: 1)),
      );
      expect(result.hearts, 5);
      expect(result.lastRegenAt, isNull);
    });

    test('does not regen before 4 hours have passed', () {
      final result = calculator.heartsAt(
        storedHearts: 3,
        lastRegenAt: base,
        now: base.add(const Duration(hours: 3, minutes: 59)),
      );
      expect(result.hearts, 3);
      expect(result.lastRegenAt, base);
    });

    test('regens 1 heart per 4h and advances timestamp', () {
      final result = calculator.heartsAt(
        storedHearts: 2,
        lastRegenAt: base,
        now: base.add(const Duration(hours: 9)),
      );
      expect(result.hearts, 4);
      expect(result.lastRegenAt, base.add(const Duration(hours: 8)));
    });

    test('caps at 5 hearts and clears timestamp when fully regenerated', () {
      final result = calculator.heartsAt(
        storedHearts: 1,
        lastRegenAt: base,
        now: base.add(const Duration(hours: 20)),
      );
      expect(result.hearts, 5);
      expect(result.lastRegenAt, isNull);
    });
  });

  group('loseOne & nextRegenIn', () {
    test('starts regen timer when dropping from 5 to 4', () {
      final after = calculator.loseOne(
        storedHearts: 5,
        lastRegenAt: null,
        now: base,
      );
      expect(after.hearts, 4);
      expect(after.lastRegenAt, base);

      final remaining = calculator.nextRegenIn(
        hearts: after.hearts,
        lastRegenAt: after.lastRegenAt,
        now: base.add(const Duration(hours: 1)),
      );
      expect(remaining, const Duration(hours: 3));
    });

    test('never drops below 0 hearts', () {
      final after = calculator.loseOne(
        storedHearts: 0,
        lastRegenAt: base,
        now: base.add(const Duration(minutes: 10)),
      );
      expect(after.hearts, 0);
      expect(after.lastRegenAt, base);
    });

    test('nextRegenIn returns null when full', () {
      expect(
        calculator.nextRegenIn(hearts: 5, lastRegenAt: null, now: base),
        isNull,
      );
    });
  });
}
