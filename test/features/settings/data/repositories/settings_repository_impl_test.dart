import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/notification_service.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:lingo_leap/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource {}

class _MockNotificationService extends Mock implements NotificationService {}

void main() {
  late SettingsLocalDataSource dataSource;
  late NotificationService notifications;
  late SettingsRepositoryImpl repository;

  const sampleSettings = AppSettings(
    dailyGoal: DailyGoal.regular,
    remindersEnabled: true,
    reminderMinutes: 19 * 60,
    soundEffectsEnabled: true,
    speakingExercisesEnabled: true,
    listeningExercisesEnabled: true,
    themePreference: AppThemePreference.system,
  );

  setUp(() {
    dataSource = _MockSettingsLocalDataSource();
    notifications = _MockNotificationService();
    repository = SettingsRepositoryImpl(dataSource, notifications);
  });

  test(
    'enabling reminders requests permission and schedules both reminders',
    () async {
      when(() => notifications.requestPermission())
          .thenAnswer((_) async => true);
      when(
        () => notifications.scheduleDailyReminder(
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
        ),
      ).thenAnswer((_) async {});
      when(() => notifications.scheduleStreakAtRiskReminder())
          .thenAnswer((_) async {});
      when(
        () => dataSource.updateReminder(
          enabled: any(named: 'enabled'),
          minutes: any(named: 'minutes'),
        ),
      ).thenAnswer((_) async => sampleSettings);

      final result = await repository.updateReminder(
        const UpdateReminderParams(enabled: true, minutes: 19 * 60 + 30),
      );

      expect(
        result,
        isA<Ok<AppSettings>>().having(
          (ok) => ok.value,
          'value',
          sampleSettings,
        ),
      );
      verify(() => notifications.scheduleDailyReminder(hour: 19, minute: 30))
          .called(1);
      verify(() => notifications.scheduleStreakAtRiskReminder()).called(1);
    },
  );

  test('disabling reminders cancels all scheduled notifications', () async {
    when(() => notifications.cancelAllReminders()).thenAnswer((_) async {});
    when(() => dataSource.updateReminder(enabled: false, minutes: 1140))
        .thenAnswer((_) async => sampleSettings);

    final result = await repository.updateReminder(
      const UpdateReminderParams(enabled: false, minutes: 1140),
    );

    expect(result, isA<Ok<AppSettings>>());
    verify(() => notifications.cancelAllReminders()).called(1);
  });
}
