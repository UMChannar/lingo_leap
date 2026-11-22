import 'package:equatable/equatable.dart';

class ReminderTime extends Equatable {
  const ReminderTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  factory ReminderTime.fromMinutes(int minutes) {
    if (minutes < 0 || minutes >= 24 * 60) {
      throw ArgumentError.value(minutes, 'minutes', 'Must be within 0..1439');
    }
    return ReminderTime(hour: minutes ~/ 60, minute: minutes % 60);
  }

  static const ReminderTime morning = ReminderTime(hour: 8, minute: 0);
  static const ReminderTime lunch = ReminderTime(hour: 12, minute: 30);
  static const ReminderTime evening = ReminderTime(hour: 19, minute: 0);

  static const List<ReminderTime> presets = [morning, lunch, evening];

  final int hour;
  final int minute;

  int get minutesSinceMidnight => hour * 60 + minute;

  bool get isPreset => presets.contains(this);

  @override
  List<Object?> get props => [hour, minute];
}
