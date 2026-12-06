import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/profile/domain/entities/achievement_progress.dart';

class AchievementsGrid extends StatelessWidget {
  const AchievementsGrid({required this.achievements, super.key});

  final List<AchievementProgress> achievements;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < achievements.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpacing.m),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _AchievementCard(item: achievements[i])),
                const SizedBox(width: AppSpacing.m),
                if (i + 1 < achievements.length)
                  Expanded(child: _AchievementCard(item: achievements[i + 1]))
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.item});

  final AchievementProgress item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;

    final (icon, title, description, accent) = switch (item.id) {
      AchievementId.firstLesson => (
        Icons.flag_rounded,
        l10n.achievementFirstLessonTitle,
        l10n.achievementFirstLessonDesc,
        colors.primary,
      ),
      AchievementId.streak7 => (
        Icons.local_fire_department_rounded,
        l10n.achievementStreak7Title,
        l10n.achievementStreak7Desc,
        game.streak,
      ),
      AchievementId.xp1000 => (
        Icons.bolt_rounded,
        l10n.achievementXp1000Title,
        l10n.achievementXp1000Desc,
        game.streak,
      ),
      AchievementId.lessons5 => (
        Icons.school_rounded,
        l10n.achievementLessons5Title,
        l10n.achievementLessons5Desc,
        game.gem,
      ),
      AchievementId.words20 => (
        Icons.menu_book_rounded,
        l10n.achievementWords20Title,
        l10n.achievementWords20Desc,
        game.gem,
      ),
      AchievementId.unitMaster => (
        Icons.workspace_premium_rounded,
        l10n.achievementUnitMasterTitle,
        l10n.achievementUnitMasterDesc,
        colors.primary,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: item.unlocked
            ? accent.withValues(alpha: 0.12)
            : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: item.unlocked ? accent : colors.outlineVariant,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: item.unlocked ? accent : colors.onSurfaceVariant,
              ),
              const Spacer(),
              Text(
                '${item.current}/${item.target}',
                style: context.textTheme.labelSmall?.copyWith(
                  color: item.unlocked ? accent : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Text(title, style: context.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            description,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          const SizedBox(height: AppSpacing.s),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 6,
              backgroundColor: colors.outlineVariant,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
