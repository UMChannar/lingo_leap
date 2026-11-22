import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';

enum OnboardingStatus { initial, loading, success, failure }

final class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.step = OnboardingStep.language,
    this.course = CourseLanguage.spanish,
    this.reason,
    this.startLevel = StartLevel.scratch,
    this.dailyGoal = DailyGoal.regular,
    this.reminderTime = ReminderTime.evening,
    this.failure,
  });

  final OnboardingStatus status;
  final OnboardingStep step;
  final CourseLanguage course;
  final LearningReason? reason;
  final StartLevel startLevel;
  final DailyGoal dailyGoal;
  final ReminderTime reminderTime;
  final Failure? failure;

  bool get canContinue => switch (step) {
    OnboardingStep.reason => reason != null,
    _ => true,
  };

  OnboardingState copyWith({
    OnboardingStatus? status,
    OnboardingStep? step,
    CourseLanguage? course,
    LearningReason? reason,
    StartLevel? startLevel,
    DailyGoal? dailyGoal,
    ReminderTime? reminderTime,
    Failure? failure,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      step: step ?? this.step,
      course: course ?? this.course,
      reason: reason ?? this.reason,
      startLevel: startLevel ?? this.startLevel,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      reminderTime: reminderTime ?? this.reminderTime,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    step,
    course,
    reason,
    startLevel,
    dailyGoal,
    reminderTime,
    failure,
  ];
}
