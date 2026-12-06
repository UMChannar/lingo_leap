import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_progress_bar.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/lesson_feedback_sheet.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/spanish_text_input_box.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/mistakes_review_cubit.dart';

class MistakesReviewPage extends StatelessWidget {
  const MistakesReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MistakesReviewCubit>(
      create: (_) => sl<MistakesReviewCubit>()..start(),
      child: const MistakesReviewScreen(),
    );
  }
}

class MistakesReviewScreen extends StatelessWidget {
  const MistakesReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<MistakesReviewCubit, MistakesReviewState>(
          builder: (context, state) {
            return switch (state.status) {
              MistakesReviewStatus.loading => LoadingView(
                semanticsLabel: l10n.commonLoading,
              ),
              MistakesReviewStatus.failure => ErrorView(
                title: l10n.practiceErrorTitle,
                message: state.failure?.message ?? '',
                onRetry: () => context.read<MistakesReviewCubit>().start(),
              ),
              MistakesReviewStatus.empty => EmptyView(
                icon: Icons.check_circle_outline_rounded,
                title: l10n.mistakesReviewEmptyTitle,
                message: l10n.mistakesReviewEmptyMessage,
                action: AppButton(
                  label: l10n.lessonContinue,
                  onPressed: () => context.pop(),
                ),
              ),
              MistakesReviewStatus.completed => SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const HopMascot(
                                width: 120,
                                gaze: HopGaze.center,
                                showCheeks: true,
                              ),
                              const SizedBox(height: AppSpacing.l),
                              Text(
                                l10n.mistakesReviewCompleteTitle,
                                textAlign: TextAlign.center,
                                style: context.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpacing.s),
                              Text(
                                l10n.mistakesReviewCompleteBody,
                                textAlign: TextAlign.center,
                                style: context.textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AppButton(
                        label: l10n.lessonContinue,
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                ),
              ),
              MistakesReviewStatus.active ||
              MistakesReviewStatus.feedback => _ActiveMistakeView(state: state),
            };
          },
        ),
      ),
    );
  }
}

class _ActiveMistakeView extends StatelessWidget {
  const _ActiveMistakeView({required this.state});

  final MistakesReviewState state;

  String _promptFor(Exercise exercise) => switch (exercise) {
    McqImageExercise(:final prompt) => prompt,
    WordBankExercise(:final prompt) => prompt,
    TypeTranslateExercise(:final prompt) => prompt,
    FillBlankExercise(:final prompt, :final translation) =>
      '$prompt ($translation)',
    SpeakExercise(:final translation) => translation,
    ListenTapExercise(:final answer) => answer,
    ListenTypeExercise(:final answer) => answer,
    MatchPairsExercise(:final pairs) => pairs.isEmpty ? '' : pairs.first.native,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = context.read<MistakesReviewCubit>();
    final exercise = state.currentExercise!;
    final isFeedback = state.status == MistakesReviewStatus.feedback;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s,
            AppSpacing.s,
            AppSpacing.xl,
            AppSpacing.s,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                tooltip: l10n.lessonClose,
                icon: const Icon(Icons.close_rounded),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: AppProgressBar(
                  value: state.progress,
                  semanticsLabel: l10n.mistakesReviewTitle,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.mistakesReviewTitle,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: colors.outlineVariant, width: 2),
                  ),
                  child: Text(
                    _promptFor(exercise),
                    style: context.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SpanishTextInputBox(
                  key: ValueKey('mistake_${state.currentIndex}_${exercise.id}'),
                  value: state.input,
                  enabled: !isFeedback,
                  onChanged: cubit.updateInput,
                  onSubmitted: cubit.submit,
                ),
              ],
            ),
          ),
        ),
        if (isFeedback && state.lastResult != null)
          LessonFeedbackSheet(
            result: state.lastResult!,
            combo: 0,
            onContinue: cubit.next,
          )
        else
          SafeArea(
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
                onPressed: state.input.trim().isEmpty ? null : cubit.submit,
              ),
            ),
          ),
      ],
    );
  }
}
