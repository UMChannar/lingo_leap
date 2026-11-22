import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';

void main() {
  test('presets', () {
    expect(ReminderTime.morning.minutesSinceMidnight, 480);
    expect(ReminderTime.lunch.minutesSinceMidnight, 750);
    expect(ReminderTime.evening.minutesSinceMidnight, 1140);
    expect(ReminderTime.presets, hasLength(3));
  });

  test('round trips through minutes', () {
    for (final minutes in [0, 59, 60, 750, 1139, 1439]) {
      expect(ReminderTime.fromMinutes(minutes).minutesSinceMidnight, minutes);
    }
  });

  test('isPreset', () {
    expect(ReminderTime.lunch.isPreset, isTrue);
    expect(const ReminderTime(hour: 7, minute: 15).isPreset, isFalse);
  });

  test('out of range minutes throw', () {
    expect(() => ReminderTime.fromMinutes(-1), throwsArgumentError);
    expect(() => ReminderTime.fromMinutes(1440), throwsArgumentError);
  });
}
