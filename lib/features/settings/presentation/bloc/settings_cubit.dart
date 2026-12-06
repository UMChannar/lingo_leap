import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/domain/usecases/get_settings.dart';
import 'package:lingo_leap/features/settings/domain/usecases/reset_local_progress.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_audio_preferences.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_reminder.dart';
import 'package:lingo_leap/features/settings/domain/usecases/update_theme_preference.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/theme_cubit.dart';

enum SettingsStatus { initial, loading, success, failure }

const Object _unset = Object();

final class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings,
    this.failure,
    this.resetCompleted = false,
  });

  final SettingsStatus status;
  final AppSettings? settings;
  final Failure? failure;
  final bool resetCompleted;

  SettingsState copyWith({
    SettingsStatus? status,
    Object? settings = _unset,
    Object? failure = _unset,
    bool? resetCompleted,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: identical(settings, _unset)
          ? this.settings
          : settings as AppSettings?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      resetCompleted: resetCompleted ?? this.resetCompleted,
    );
  }

  @override
  List<Object?> get props => [status, settings, failure, resetCompleted];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._getSettings,
    this._updateDailyGoal,
    this._updateReminder,
    this._updateAudioPreferences,
    this._updateThemePreference,
    this._resetLocalProgress,
    this._themeCubit,
  ) : super(const SettingsState());

  final GetSettings _getSettings;
  final UpdateDailyGoal _updateDailyGoal;
  final UpdateReminder _updateReminder;
  final UpdateAudioPreferences _updateAudioPreferences;
  final UpdateThemePreference _updateThemePreference;
  final ResetLocalProgress _resetLocalProgress;
  final ThemeCubit _themeCubit;

  Future<void> load() async {
    emit(state.copyWith(status: SettingsStatus.loading, failure: null));
    final result = await _getSettings(const NoParams());
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> setDailyGoal(DailyGoal goal) async {
    final result = await _updateDailyGoal(goal);
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> setReminder({
    required bool enabled,
    required int minutes,
  }) async {
    final result = await _updateReminder(
      UpdateReminderParams(enabled: enabled, minutes: minutes),
    );
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> setSoundEffects(bool enabled) async {
    final result = await _updateAudioPreferences(
      UpdateAudioPreferencesParams(soundEffectsEnabled: enabled),
    );
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> setSpeakingExercises(bool enabled) async {
    final result = await _updateAudioPreferences(
      UpdateAudioPreferencesParams(speakingExercisesEnabled: enabled),
    );
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> setListeningExercises(bool enabled) async {
    final result = await _updateAudioPreferences(
      UpdateAudioPreferencesParams(listeningExercisesEnabled: enabled),
    );
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> setTheme(AppThemePreference preference) async {
    final result = await _updateThemePreference(preference);
    if (isClosed) return;
    if (result case Ok(:final value)) {
      _themeCubit.apply(value.themePreference);
    }
    _emitResult(result);
  }

  Future<void> resetProgress() async {
    final result = await _resetLocalProgress(const NoParams());
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(resetCompleted: true, failure: null));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  void _emitResult(Result<AppSettings> result) {
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        status: SettingsStatus.success,
        settings: value,
        failure: null,
        resetCompleted: false,
      ),
      Err(:final failure) => state.copyWith(
        status: state.settings == null
            ? SettingsStatus.failure
            : SettingsStatus.success,
        failure: failure,
      ),
    });
  }
}
