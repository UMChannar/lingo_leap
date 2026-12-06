import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:lingo_leap/features/settings/presentation/pages/settings_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit {}

void main() {
  testWidgets(
    'SettingsScreen renders all sections and dispatches theme chip tap at 360dp',
    (tester) async {
      final cubit = _MockSettingsCubit();
      when(() => cubit.setTheme(AppThemePreference.dark))
          .thenAnswer((_) async {});
      const state = SettingsState(
        status: SettingsStatus.success,
        settings: AppSettings(
          dailyGoal: DailyGoal.regular,
          remindersEnabled: true,
          reminderMinutes: 19 * 60,
          soundEffectsEnabled: true,
          speakingExercisesEnabled: true,
          listeningExercisesEnabled: true,
          themePreference: AppThemePreference.system,
        ),
      );
      whenListen(
        cubit,
        const Stream<SettingsState>.empty(),
        initialState: state,
      );

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpApp(
          const SettingsScreen(),
          providers: [BlocProvider<SettingsCubit>.value(value: cubit)],
          theme: theme,
          surfaceSize: const Size(360, 780),
          textScale: 1.3,
        );
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Daily reminder'), findsOneWidget);
        expect(find.text('Sound effects'), findsOneWidget);
        expect(find.text('Appearance'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await tester.ensureVisible(find.text('Dark'));
      await tester.tap(find.text('Dark'));
      verify(() => cubit.setTheme(AppThemePreference.dark)).called(1);
    },
  );
}
