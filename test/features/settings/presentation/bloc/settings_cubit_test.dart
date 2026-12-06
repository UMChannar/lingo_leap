import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/domain/usecases/get_settings.dart';
import 'package:lingo_leap/features/settings/domain/usecases/reset_local_progress.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_audio_preferences.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_reminder.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_theme_preference.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetSettings extends Mock implements GetSettings {}

class _MockUpdateDailyGoal extends Mock implements UpdateDailyGoal {}

class _MockUpdateReminder extends Mock implements UpdateReminder {}

class _MockUpdateAudioPreferences extends Mock
    implements UpdateAudioPreferences {}

class _MockUpdateThemePreference extends Mock
    implements UpdateThemePreference {}

class _MockResetLocalProgress extends Mock implements ResetLocalProgress {}

class _MockPrefs extends Mock implements PreferencesService {}

void main() {
  late GetSettings getSettings;
  late UpdateDailyGoal updateDailyGoal;
  late UpdateReminder updateReminder;
  late UpdateAudioPreferences updateAudio;
  late UpdateThemePreference updateTheme;
  late ResetLocalProgress resetProgress;
  late ThemeCubit themeCubit;

  const baseSettings = AppSettings(
    dailyGoal: DailyGoal.regular,
    remindersEnabled: false,
    reminderMinutes: 1140,
    soundEffectsEnabled: true,
    speakingExercisesEnabled: true,
    listeningExercisesEnabled: true,
    themePreference: AppThemePreference.system,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(DailyGoal.regular);
    registerFallbackValue(
      const UpdateReminderParams(enabled: false, minutes: 0),
    );
    registerFallbackValue(const UpdateAudioPreferencesParams());
    registerFallbackValue(AppThemePreference.system);
  });

  setUp(() {
    getSettings = _MockGetSettings();
    updateDailyGoal = _MockUpdateDailyGoal();
    updateReminder = _MockUpdateReminder();
    updateAudio = _MockUpdateAudioPreferences();
    updateTheme = _MockUpdateThemePreference();
    resetProgress = _MockResetLocalProgress();
    final prefs = _MockPrefs();
    when(() => prefs.themeMode).thenReturn('system');
    themeCubit = ThemeCubit(prefs);
  });

  tearDown(() => themeCubit.close());

  SettingsCubit buildCubit() => SettingsCubit(
    getSettings,
    updateDailyGoal,
    updateReminder,
    updateAudio,
    updateTheme,
    resetProgress,
    themeCubit,
  );

  blocTest<SettingsCubit, SettingsState>(
    'setTheme updates both SettingsCubit and ThemeCubit',
    build: () {
      const darkSettings = AppSettings(
        dailyGoal: DailyGoal.regular,
        remindersEnabled: false,
        reminderMinutes: 1140,
        soundEffectsEnabled: true,
        speakingExercisesEnabled: true,
        listeningExercisesEnabled: true,
        themePreference: AppThemePreference.dark,
      );
      when(() => updateTheme(AppThemePreference.dark))
          .thenAnswer((_) async => const Ok(darkSettings));
      return buildCubit();
    },
    act: (cubit) => cubit.setTheme(AppThemePreference.dark),
    verify: (cubit) {
      expect(cubit.state.settings?.themePreference, AppThemePreference.dark);
      expect(themeCubit.state, ThemeMode.dark);
    },
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetProgress sets resetCompleted on success',
    build: () {
      when(() => getSettings(any()))
          .thenAnswer((_) async => const Ok(baseSettings));
      when(() => resetProgress(any()))
          .thenAnswer((_) async => const Ok<void>(null));
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.resetProgress();
    },
    verify: (cubit) {
      expect(cubit.state.resetCompleted, isTrue);
    },
  );
}
