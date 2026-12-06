import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';

enum AppThemePreference {
  system,
  light,
  dark;

  static AppThemePreference fromName(String value) {
    for (final item in values) {
      if (item.name == value) return item;
    }
    return AppThemePreference.system;
  }
}

class AppSettings extends Equatable {
  const AppSettings({
    required this.dailyGoal,
    required this.remindersEnabled,
    required this.reminderMinutes,
    required this.soundEffectsEnabled,
    required this.speakingExercisesEnabled,
    required this.listeningExercisesEnabled,
    required this.themePreference,
  });

  final DailyGoal dailyGoal;
  final bool remindersEnabled;
  final int reminderMinutes;
  final bool soundEffectsEnabled;
  final bool speakingExercisesEnabled;
  final bool listeningExercisesEnabled;
  final AppThemePreference themePreference;

  int get reminderHour => (reminderMinutes ~/ 60).clamp(0, 23);
  int get reminderMinute => (reminderMinutes % 60).clamp(0, 59);

  @override
  List<Object?> get props => [
    dailyGoal,
    remindersEnabled,
    reminderMinutes,
    soundEffectsEnabled,
    speakingExercisesEnabled,
    listeningExercisesEnabled,
    themePreference,
  ];
}

class UpdateReminderParams extends Equatable {
  const UpdateReminderParams({required this.enabled, required this.minutes});

  final bool enabled;
  final int minutes;

  @override
  List<Object?> get props => [enabled, minutes];
}

class UpdateAudioPreferencesParams extends Equatable {
  const UpdateAudioPreferencesParams({
    this.soundEffectsEnabled,
    this.speakingExercisesEnabled,
    this.listeningExercisesEnabled,
  });

  final bool? soundEffectsEnabled;
  final bool? speakingExercisesEnabled;
  final bool? listeningExercisesEnabled;

  @override
  List<Object?> get props => [
    soundEffectsEnabled,
    speakingExercisesEnabled,
    listeningExercisesEnabled,
  ];
}
