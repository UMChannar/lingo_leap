import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(PreferencesService prefs)
    : super(_toThemeMode(AppThemePreference.fromName(prefs.themeMode)));

  void apply(AppThemePreference preference) {
    emit(_toThemeMode(preference));
  }

  static ThemeMode _toThemeMode(AppThemePreference preference) {
    return switch (preference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
  }
}
