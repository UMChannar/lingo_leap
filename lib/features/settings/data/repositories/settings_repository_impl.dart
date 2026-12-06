import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/notification_service.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(
    this._localDataSource,
    this._notificationService,
  );

  final SettingsLocalDataSource _localDataSource;
  final NotificationService _notificationService;

  @override
  Future<Result<AppSettings>> getSettings() =>
      guard(_localDataSource.getSettings, cacheMessage: loadFailureMessage);

  @override
  Future<Result<AppSettings>> updateDailyGoal(DailyGoal goal) =>
      guard(() => _localDataSource.updateDailyGoal(goal));

  @override
  Future<Result<AppSettings>> updateReminder(UpdateReminderParams params) {
    return guard(() async {
      var effectiveEnabled = params.enabled;
      if (params.enabled) {
        final granted = await _notificationService.requestPermission();
        if (granted) {
          await _notificationService.scheduleDailyReminder(
            hour: (params.minutes ~/ 60).clamp(0, 23),
            minute: (params.minutes % 60).clamp(0, 59),
          );
          await _notificationService.scheduleStreakAtRiskReminder();
        } else {
          effectiveEnabled = false;
        }
      } else {
        await _notificationService.cancelAllReminders();
      }
      return _localDataSource.updateReminder(
        enabled: effectiveEnabled,
        minutes: params.minutes,
      );
    });
  }

  @override
  Future<Result<AppSettings>> updateAudioPreferences(
    UpdateAudioPreferencesParams params,
  ) => guard(() => _localDataSource.updateAudioPreferences(params));

  @override
  Future<Result<AppSettings>> updateThemePreference(
    AppThemePreference preference,
  ) => guard(() => _localDataSource.updateThemePreference(preference));

  @override
  Future<Result<void>> resetLocalProgress() =>
      guard(_localDataSource.resetLocalProgress);
}
