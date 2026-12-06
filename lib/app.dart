import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<OnboardingStatusCubit>.value(
          value: sl<OnboardingStatusCubit>(),
        ),
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            routerConfig: sl<GoRouter>(),
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
