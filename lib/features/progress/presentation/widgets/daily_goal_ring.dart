import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class DailyGoalRing extends StatelessWidget {
  const DailyGoalRing({
    required this.todayXp,
    required this.dailyGoalXp,
    this.size = 76,
    super.key,
  });

  final int todayXp;
  final int dailyGoalXp;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;
    final progress = dailyGoalXp <= 0
        ? 1.0
        : (todayXp / dailyGoalXp).clamp(0.0, 1.0);
    final goalMet = dailyGoalXp > 0 && todayXp >= dailyGoalXp;

    return Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: colors.outlineVariant,
                  color: goalMet ? colors.primary : game.streak,
                ),
              ),
              Icon(
                goalMet ? Icons.check_rounded : Icons.bolt_rounded,
                size: 28,
                color: goalMet ? colors.primary : game.streak,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.l),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                goalMet
                    ? l10n.progressDailyGoalMet
                    : l10n.progressDailyGoalTitle,
                style: context.textTheme.titleMedium?.copyWith(
                  color: goalMet ? colors.primary : colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.progressDailyGoalProgress(todayXp, dailyGoalXp),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
