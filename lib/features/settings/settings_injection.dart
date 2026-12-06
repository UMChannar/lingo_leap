import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/services/notification_service.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:lingo_leap/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lingo_leap/features/settings/domain/repositories/settings_repository.dart';
import 'package:lingo_leap/features/settings/domain/usecases/get_settings.dart';
import 'package:lingo_leap/features/settings/domain/usecases/reset_local_progress.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_audio_preferences.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_reminder.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_theme_preference.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:sqflite/sqflite.dart';

void registerSettingsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(sl<PreferencesService>()),
    )
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSource(
        sl<Database>(),
        sl<PreferencesService>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        sl<SettingsLocalDataSource>(),
        sl<NotificationService>(),
      ),
    )
    ..registerLazySingleton<GetSettings>(
      () => GetSettings(sl<SettingsRepository>()),
    )
    ..registerLazySingleton<UpdateDailyGoal>(
      () => UpdateDailyGoal(sl<SettingsRepository>()),
    )
    ..registerLazySingleton<UpdateReminder>(
      () => UpdateReminder(sl<SettingsRepository>()),
    )
    ..registerLazySingleton<UpdateAudioPreferences>(
      () => UpdateAudioPreferences(sl<SettingsRepository>()),
    )
    ..registerLazySingleton<UpdateThemePreference>(
      () => UpdateThemePreference(sl<SettingsRepository>()),
    )
    ..registerLazySingleton<ResetLocalProgress>(
      () => ResetLocalProgress(sl<SettingsRepository>()),
    )
    ..registerFactory<SettingsCubit>(
      () => SettingsCubit(
        sl<GetSettings>(),
        sl<UpdateDailyGoal>(),
        sl<UpdateReminder>(),
        sl<UpdateAudioPreferences>(),
        sl<UpdateThemePreference>(),
        sl<ResetLocalProgress>(),
        sl<ThemeCubit>(),
      ),
    );
}
