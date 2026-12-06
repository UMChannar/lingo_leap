import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';

abstract interface class SettingsRepository {
  Future<Result<AppSettings>> getSettings();

  Future<Result<AppSettings>> updateDailyGoal(DailyGoal goal);

  Future<Result<AppSettings>> updateReminder(UpdateReminderParams params);

  Future<Result<AppSettings>> updateAudioPreferences(
    UpdateAudioPreferencesParams params,
  );

  Future<Result<AppSettings>> updateThemePreference(
    AppThemePreference preference,
  );

  Future<Result<void>> resetLocalProgress();
}
