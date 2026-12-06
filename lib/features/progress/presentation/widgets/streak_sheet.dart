import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_state.dart';
import 'package:lingo_leap/features/progress/presentation/widgets/daily_goal_ring.dart';

Future<void> showStreakSheet(BuildContext context, ProgressCubit cubit) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => BlocProvider<ProgressCubit>.value(
      value: cubit,
      child: const _StreakSheetContent(),
    ),
  );
}

class _StreakSheetContent extends StatelessWidget {
  const _StreakSheetContent();

  static const _streakService = StreakService();
  static const _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;

    return SafeArea(
      top: false,
      child: BlocBuilder<ProgressCubit, ProgressState>(
        builder: (context, state) {
          final progress = state.progress;
          if (progress == null) return const SizedBox.shrink();

          final today = DateTime.now();
          final days = List<DateTime>.generate(
            7,
            (i) => today.subtract(Duration(days: 6 - i)),
          );
          final canBuyFreeze =
              !state.isBusy &&
              progress.gems >= StreakService.freezeCostGems &&
              progress.streakFreezes < StreakService.maxFreezes;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.s,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const GameIcon(kind: GameIconKind.streak, size: 32),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.progressStreakTitle(progress.streakCurrent),
                            style: context.textTheme.headlineSmall,
                          ),
                          Text(
                            l10n.progressLongestStreak(progress.streakLongest),
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: colors.outlineVariant, width: 2),
                  ),
                  child: DailyGoalRing(
                    todayXp: progress.todayXp,
                    dailyGoalXp: progress.dailyGoalXp,
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                Text(
                  l10n.progressStreakCalendarTitle,
                  style: context.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in days)
                      _CalendarDayDot(
                        label: _weekdayLabels[day.weekday - 1],
                        active: progress.activeDates.contains(
                          _streakService.localDateKey(day),
                        ),
                        activeColor: game.streak,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                Text(
                  l10n.progressStreakFreezesLabel(progress.streakFreezes),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (state.actionFailure != null) ...[
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    state.actionFailure!.message,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.m),
                AppButton(
                  label: l10n.progressBuyFreeze,
                  variant: AppButtonVariant.secondary,
                  onPressed: canBuyFreeze
                      ? () => context.read<ProgressCubit>().buyStreakFreeze()
                      : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CalendarDayDot extends StatelessWidget {
  const _CalendarDayDot({
    required this.label,
    required this.active,
    required this.activeColor,
  });

  final String label;
  final bool active;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? activeColor : colors.surfaceContainerLow,
            border: Border.all(
              color: active ? activeColor : colors.outlineVariant,
              width: 2,
            ),
          ),
          child: active
              ? Icon(Icons.check_rounded, size: 18, color: colors.onPrimary)
              : null,
        ),
      ],
    );
  }
}
