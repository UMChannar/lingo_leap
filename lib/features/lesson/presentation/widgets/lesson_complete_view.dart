import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/presentation/widgets/daily_goal_ring.dart';

class LessonCompleteView extends StatelessWidget {
  const LessonCompleteView({
    required this.lessonTitle,
    required this.isCheckpoint,
    required this.accuracyPercent,
    required this.elapsed,
    required this.exerciseCount,
    required this.isFirstCompletedLesson,
    required this.onContinue,
    required this.onCreateAccount,
    this.reward,
    super.key,
  });

  final String lessonTitle;
  final bool isCheckpoint;
  final int accuracyPercent;
  final Duration elapsed;
  final int exerciseCount;
  final LessonRewardResult? reward;
  final bool isFirstCompletedLesson;
  final VoidCallback onContinue;
  final VoidCallback onCreateAccount;

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 35999);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;
    final breakdown = reward?.xpBreakdown;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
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
                        isCheckpoint
                            ? l10n.lessonCheckpointCompleteTitle
                            : l10n.lessonCompleteTitle,
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        l10n.lessonCompleteSubtitle(lessonTitle),
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: breakdown != null
                                  ? l10n.lessonStatXp
                                  : l10n.lessonStatExercises,
                              value: breakdown != null
                                  ? '+${breakdown.totalXp}'
                                  : '$exerciseCount',
                              accent: game.streak,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.m),
                          Expanded(
                            child: _StatCard(
                              label: l10n.lessonStatAccuracy,
                              value: '$accuracyPercent%',
                              accent: colors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.m),
                          Expanded(
                            child: _StatCard(
                              label: l10n.lessonStatTime,
                              value: _formatDuration(elapsed),
                              accent: game.gem,
                            ),
                          ),
                        ],
                      ),
                      if (breakdown != null &&
                          (breakdown.comboBonus > 0 ||
                              breakdown.perfectBonus > 0 ||
                              breakdown.gemsEarned > 0)) ...[
                        const SizedBox(height: AppSpacing.m),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: AppSpacing.s,
                          runSpacing: AppSpacing.s,
                          children: [
                            if (breakdown.comboBonus > 0)
                              _BonusPill(
                                label: l10n.lessonBonusCombo(
                                  breakdown.comboBonus,
                                ),
                                color: game.streak,
                              ),
                            if (breakdown.perfectBonus > 0)
                              _BonusPill(
                                label: l10n.lessonBonusPerfect(
                                  breakdown.perfectBonus,
                                ),
                                color: colors.primary,
                              ),
                            if (breakdown.gemsEarned > 0)
                              _BonusPill(
                                label: l10n.lessonGemsEarned(
                                  breakdown.gemsEarned,
                                ),
                                color: game.gem,
                              ),
                          ],
                        ),
                      ],
                      if (reward != null) ...[
                        const SizedBox(height: AppSpacing.l),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.l),
                          decoration: BoxDecoration(
                            color: reward!.dailyGoalMetNow
                                ? colors.primaryContainer
                                : colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            border: Border.all(
                              color: reward!.dailyGoalMetNow
                                  ? colors.primary
                                  : colors.outlineVariant,
                              width: 2,
                            ),
                          ),
                          child: DailyGoalRing(
                            todayXp: reward!.todayXpAfter,
                            dailyGoalXp: reward!.dailyGoalXp,
                            size: 64,
                          ),
                        ),
                      ],
                      if (isFirstCompletedLesson) ...[
                        const SizedBox(height: AppSpacing.l),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            border: Border.all(
                              color: colors.outlineVariant,
                              width: 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.l),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.lessonSaveProgressTitle,
                                  style: context.textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  l10n.lessonSaveProgressBody,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.m),
                                AppButton(
                                  label: l10n.lessonSaveProgressAction,
                                  variant: AppButtonVariant.secondary,
                                  onPressed: onCreateAccount,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            AppButton(label: l10n.lessonContinue, onPressed: onContinue),
          ],
        ),
      ),
    );
  }
}

class _BonusPill extends StatelessWidget {
  const _BonusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.gameColors.onAccent,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s,
                vertical: AppSpacing.m,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: context.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
