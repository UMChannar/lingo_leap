import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_hub_cubit.dart';

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PracticeHubCubit>(
      create: (_) => sl<PracticeHubCubit>()..start(),
      child: const PracticeScreen(),
    );
  }
}

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.m,
              AppSpacing.xl,
              AppSpacing.m,
            ),
            child: Text(
              l10n.practiceTitle,
              style: context.textTheme.headlineMedium,
            ),
          ),
          Divider(
            height: 2,
            thickness: 2,
            color: context.colors.outlineVariant,
          ),
          Expanded(
            child: BlocBuilder<PracticeHubCubit, PracticeHubState>(
              builder: (context, state) {
                return switch (state.status) {
                  PracticeHubStatus.initial || PracticeHubStatus.loading =>
                    LoadingView(semanticsLabel: l10n.practiceLoadingLabel),
                  PracticeHubStatus.failure => ErrorView(
                    title: l10n.practiceErrorTitle,
                    message: state.failure?.message ?? '',
                    onRetry: () => context.read<PracticeHubCubit>().start(),
                  ),
                  PracticeHubStatus.empty => EmptyView(
                    icon: Icons.fitness_center_rounded,
                    title: l10n.practiceEmptyTitle,
                    message: l10n.practiceEmptyMessage,
                  ),
                  PracticeHubStatus.success => SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PracticeCard(
                          icon: Icons.bolt_rounded,
                          accent: context.colors.primary,
                          title: l10n.practiceSrsTitle,
                          subtitle: l10n.practiceSrsSubtitle(
                            state.overview!.dueWordsCount,
                          ),
                          buttonLabel: l10n.practiceStartButton,
                          onPressed: state.overview!.totalWordsCount > 0
                              ? () => context.pushNamed(
                                  Routes.practiceSessionName,
                                )
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.l),
                        _PracticeCard(
                          icon: Icons.refresh_rounded,
                          accent: context.gameColors.heart,
                          title: l10n.practiceMistakesTitle,
                          subtitle: l10n.practiceMistakesSubtitle(
                            state.overview!.mistakesCount,
                          ),
                          buttonLabel: l10n.practiceMistakesButton,
                          secondary: true,
                          onPressed: state.overview!.mistakesCount > 0
                              ? () =>
                                    context.pushNamed(Routes.mistakesReviewName)
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.l),
                        _PracticeCard(
                          icon: Icons.menu_book_rounded,
                          accent: context.gameColors.gem,
                          title: l10n.practiceVocabTitle,
                          subtitle: l10n.practiceVocabSubtitle(
                            state.overview!.totalWordsCount,
                          ),
                          buttonLabel: l10n.practiceVocabButton,
                          secondary: true,
                          onPressed: state.overview!.totalWordsCount > 0
                              ? () => context.pushNamed(Routes.vocabularyName)
                              : null,
                        ),
                      ],
                    ),
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.secondary = false,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.outlineVariant, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          AppButton(
            label: buttonLabel,
            variant: secondary
                ? AppButtonVariant.secondary
                : AppButtonVariant.primary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
