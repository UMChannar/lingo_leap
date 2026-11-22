import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/daily_goal_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/language_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/level_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/reason_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/reminder_step.dart';

class OnboardingStepBody extends StatelessWidget {
  const OnboardingStepBody({
    required this.state,
    required this.cubit,
    required this.onPickCustomTime,
    super.key,
  });

  final OnboardingState state;
  final OnboardingCubit cubit;
  final VoidCallback onPickCustomTime;

  @override
  Widget build(BuildContext context) {
    final body = switch (state.step) {
      OnboardingStep.language => LanguageStep(
        selected: state.course,
        onSelected: cubit.selectCourse,
      ),
      OnboardingStep.reason => ReasonStep(
        course: state.course,
        selected: state.reason,
        onSelected: cubit.selectReason,
      ),
      OnboardingStep.level => LevelStep(
        course: state.course,
        selected: state.startLevel,
        onSelected: cubit.selectStartLevel,
      ),
      OnboardingStep.dailyGoal => DailyGoalStep(
        selected: state.dailyGoal,
        onSelected: cubit.selectDailyGoal,
      ),
      OnboardingStep.reminder => ReminderStep(
        time: state.reminderTime,
        course: state.course,
        goal: state.dailyGoal,
        onPreset: cubit.selectReminderTime,
        onCustom: onPickCustomTime,
      ),
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.s,
      ),
      child: body,
    );
  }
}
