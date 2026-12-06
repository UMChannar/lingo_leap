import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/app_progress_bar.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_session_cubit.dart';

class PracticeSessionPage extends StatelessWidget {
  const PracticeSessionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PracticeSessionCubit>(
      create: (_) => sl<PracticeSessionCubit>()..start(),
      child: const PracticeSessionScreen(),
    );
  }
}

class PracticeSessionScreen extends StatelessWidget {
  const PracticeSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<PracticeSessionCubit, PracticeSessionState>(
          builder: (context, state) {
            return switch (state.status) {
              PracticeSessionStatus.loading => LoadingView(
                semanticsLabel: l10n.commonLoading,
              ),
              PracticeSessionStatus.failure => ErrorView(
                title: l10n.practiceErrorTitle,
                message: state.failure?.message ?? '',
                onRetry: () => context.read<PracticeSessionCubit>().start(),
              ),
              PracticeSessionStatus.empty => EmptyView(
                icon: Icons.school_outlined,
                title: l10n.practiceSessionEmptyTitle,
                message: l10n.practiceSessionEmptyMessage,
                action: AppButton(
                  label: l10n.lessonBackToPath,
                  onPressed: () => context.pop(),
                ),
              ),
              PracticeSessionStatus.completed => Padding(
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
                              l10n.practiceSessionCompleteTitle,
                              textAlign: TextAlign.center,
                              style: context.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.s),
                            Text(
                              l10n.practiceSessionCompleteBody(
                                state.words.length,
                              ),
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
              PracticeSessionStatus.active => _ActiveWordReview(state: state),
            };
          },
        ),
      ),
    );
  }
}

class _ActiveWordReview extends StatelessWidget {
  const _ActiveWordReview({required this.state});

  final PracticeSessionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = context.read<PracticeSessionCubit>();
    final word = state.currentWord!;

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
                  semanticsLabel: l10n.practiceSessionTitle,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xxl),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: colors.outlineVariant, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton.filledTonal(
                      onPressed: cubit.speakCurrent,
                      tooltip: l10n.lessonPlayAudio,
                      iconSize: 32,
                      icon: Icon(
                        Icons.volume_up_rounded,
                        color: context.lessonColors.selectionBorder,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.l),
                    Text(
                      word.target,
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineMedium,
                    ),
                    if (state.revealed) ...[
                      const SizedBox(height: AppSpacing.l),
                      Divider(color: colors.outlineVariant, thickness: 2),
                      const SizedBox(height: AppSpacing.l),
                      Text(
                        word.native,
                        textAlign: TextAlign.center,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.s,
            AppSpacing.xl,
            AppSpacing.l,
          ),
          child: state.revealed
              ? Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l10n.practiceSessionStillLearning,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => cubit.rateCurrent(quality: 2),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: AppButton(
                        label: l10n.practiceSessionGotIt,
                        onPressed: () => cubit.rateCurrent(quality: 5),
                      ),
                    ),
                  ],
                )
              : AppButton(
                  label: l10n.practiceSessionReveal,
                  onPressed: cubit.reveal,
                ),
        ),
      ],
    );
  }
}
