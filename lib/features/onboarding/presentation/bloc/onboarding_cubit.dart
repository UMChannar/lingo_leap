import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._completeOnboarding) : super(const OnboardingState());

  final CompleteOnboarding _completeOnboarding;

  void selectCourse(CourseLanguage course) {
    if (!course.isAvailable) return;
    emit(state.copyWith(course: course));
  }

  void selectReason(LearningReason reason) =>
      emit(state.copyWith(reason: reason));

  void selectStartLevel(StartLevel level) {
    if (!level.isAvailable) return;
    emit(state.copyWith(startLevel: level));
  }

  void selectDailyGoal(DailyGoal goal) => emit(state.copyWith(dailyGoal: goal));

  void selectReminderTime(ReminderTime time) =>
      emit(state.copyWith(reminderTime: time));

  void nextStep() {
    final next = state.step.next;
    if (next == null || !state.canContinue) return;
    emit(state.copyWith(step: next));
  }

  void previousStep() {
    final previous = state.step.previous;
    if (previous == null) return;
    emit(state.copyWith(step: previous));
  }

  Future<void> submit({required bool remindersEnabled}) async {
    final reason = state.reason;
    if (state.status == OnboardingStatus.loading || reason == null) return;
    emit(state.copyWith(status: OnboardingStatus.loading));
    final result = await _completeOnboarding(
      LearningPreferences(
        course: state.course,
        reason: reason,
        startLevel: state.startLevel,
        dailyGoal: state.dailyGoal,
        reminderTime: state.reminderTime,
        remindersEnabled: remindersEnabled,
      ),
    );
    switch (result) {
      case Ok():
        emit(state.copyWith(status: OnboardingStatus.success));
      case Err(:final failure):
        emit(
          state.copyWith(status: OnboardingStatus.failure, failure: failure),
        );
    }
  }
}
