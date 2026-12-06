import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/services/sound_effects_service.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_phase.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_state.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/exercise_widget_registry.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/lesson_complete_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/lesson_feedback_sheet.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/lesson_quit_sheet.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/lesson_top_bar.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/out_of_hearts_view.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key});

  Future<void> _confirmAndQuit(BuildContext context) async {
    final shouldQuit = await showLessonQuitSheet(context);
    if (shouldQuit && context.mounted) {
      context.pop();
    }
  }

  void _triggerHaptics(LessonState previous, LessonState current) {
    final sfx = sl.isRegistered<SoundEffectsService>()
        ? sl<SoundEffectsService>()
        : null;
    if (previous.phase != LessonPhase.completed &&
        current.phase == LessonPhase.completed) {
      HapticFeedback.mediumImpact();
      if (sfx != null) unawaited(sfx.playComplete());
      return;
    }
    if (previous.phase != LessonPhase.feedback &&
        current.phase == LessonPhase.feedback) {
      if (current.lastResult?.correct ?? false) {
        HapticFeedback.lightImpact();
        if (sfx != null) unawaited(sfx.playCorrect());
      } else {
        HapticFeedback.heavyImpact();
        if (sfx != null) unawaited(sfx.playWrong());
      }
      return;
    }
    if (current.phase == LessonPhase.outOfHearts &&
        previous.phase != LessonPhase.outOfHearts) {
      HapticFeedback.heavyImpact();
      if (sfx != null) unawaited(sfx.playWrong());
      return;
    }
    final prevAnswer = previous.answer;
    final currAnswer = current.answer;
    if (currAnswer is MatchPairsAnswer && prevAnswer is MatchPairsAnswer) {
      if (currAnswer.hasMismatch && !prevAnswer.hasMismatch) {
        HapticFeedback.heavyImpact();
        if (sfx != null) unawaited(sfx.playWrong());
      } else if (currAnswer.matchedTargets.length >
          prevAnswer.matchedTargets.length) {
        HapticFeedback.lightImpact();
        if (sfx != null) unawaited(sfx.playCorrect());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<LessonBloc, LessonState>(
      listenWhen: (previous, current) {
        _triggerHaptics(previous, current);
        return false;
      },
      listener: (context, _) {},
      child: BlocBuilder<LessonBloc, LessonState>(
        builder: (context, state) {
          return PopScope(
            canPop: !state.isInSession,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && state.isInSession) {
                _confirmAndQuit(context);
              }
            },
            child: Scaffold(
              body: switch (state.phase) {
                LessonPhase.loading => SafeArea(
                  child: Column(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IconButton(
                          onPressed: () => context.pop(),
                          tooltip: l10n.lessonClose,
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
                      Expanded(
                        child: LoadingView(
                          semanticsLabel: l10n.lessonLoadingLabel,
                        ),
                      ),
                    ],
                  ),
                ),
                LessonPhase.failure => SafeArea(
                  child: Column(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IconButton(
                          onPressed: () => context.pop(),
                          tooltip: l10n.lessonClose,
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
                      Expanded(
                        child: ErrorView(
                          title: l10n.lessonErrorTitle,
                          message: state.failure?.message ?? '',
                          onRetry: () => context.read<LessonBloc>().add(
                            const LessonRetried(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                LessonPhase.empty => SafeArea(
                  child: EmptyView(
                    icon: Icons.school_outlined,
                    title: l10n.lessonEmptyTitle,
                    message: l10n.lessonEmptyMessage,
                    action: AppButton(
                      label: l10n.lessonBackToPath,
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                LessonPhase.completed => LessonCompleteView(
                  lessonTitle: state.content?.lesson.title ?? '',
                  isCheckpoint:
                      state.content?.lesson.kind == LessonKind.checkpoint,
                  accuracyPercent: state.accuracyPercent,
                  elapsed: state.elapsed,
                  exerciseCount: state.queue.initialCount,
                  reward: state.reward,
                  isFirstCompletedLesson: state.isFirstCompletedLesson,
                  onContinue: () => context.pop(),
                  onCreateAccount: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.accountComingSoon)),
                      );
                  },
                ),
                LessonPhase.outOfHearts => OutOfHeartsView(
                  onTryAgain: () =>
                      context.read<LessonBloc>().add(const LessonRestarted()),
                  onExit: () => context.pop(),
                ),
                LessonPhase.answering ||
                LessonPhase.checking ||
                LessonPhase.feedback => _LessonActiveView(
                  state: state,
                  onClose: () => _confirmAndQuit(context),
                ),
              },
            ),
          );
        },
      ),
    );
  }
}

class _LessonActiveView extends StatelessWidget {
  const _LessonActiveView({required this.state, required this.onClose});

  final LessonState state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exercise = state.currentExercise;
    final bloc = context.read<LessonBloc>();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LessonTopBar(
            progress: state.progress,
            hearts: state.hearts,
            onClose: onClose,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.m,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.queue.isCurrentRetry) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.m,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: context.lessonColors.wrongBackground,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          l10n.lessonRetryBadge,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.lessonColors.wrongForeground,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.m),
                  ],
                  if (exercise != null)
                    AnimatedSwitcher(
                      duration: AppMotion.transition,
                      child: KeyedSubtree(
                        key: ValueKey(
                          '${state.queue.currentIndex}_${exercise.id}',
                        ),
                        child: ExerciseWidgetRegistry(
                          exercise: exercise,
                          answer: state.answer,
                          enabled: state.phase == LessonPhase.answering,
                          isListening: state.isListening,
                          speechUnavailable: state.speechUnavailable,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.transition,
            transitionBuilder: (child, animation) => SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child:
                state.phase == LessonPhase.feedback && state.lastResult != null
                ? LessonFeedbackSheet(
                    key: ValueKey('feedback_${state.queue.currentIndex}'),
                    result: state.lastResult!,
                    combo: state.combo,
                    onContinue: () => bloc.add(const ContinuePressed()),
                  )
                : state.showsCheckButton
                ? SafeArea(
                    key: const ValueKey('check_footer'),
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.s,
                        AppSpacing.xl,
                        AppSpacing.l,
                      ),
                      child: AppButton(
                        label: l10n.lessonCheck,
                        onPressed: state.canCheck
                            ? () => bloc.add(const AnswerSubmitted())
                            : null,
                      ),
                    ),
                  )
                : const SafeArea(
                    key: ValueKey('empty_footer'),
                    top: false,
                    child: SizedBox(height: AppSpacing.l),
                  ),
          ),
        ],
      ),
    );
  }
}
