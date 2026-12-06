import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_state.dart';

Future<void> showGemsSheet(BuildContext context, ProgressCubit cubit) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => BlocProvider<ProgressCubit>.value(
      value: cubit,
      child: const _GemsSheetContent(),
    ),
  );
}

class _GemsSheetContent extends StatelessWidget {
  const _GemsSheetContent();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return SafeArea(
      top: false,
      child: BlocBuilder<ProgressCubit, ProgressState>(
        builder: (context, state) {
          final progress = state.progress;
          if (progress == null) return const SizedBox.shrink();

          final canRefill =
              !state.isBusy &&
              progress.hearts < HeartsCalculator.maxHearts &&
              progress.gems >= HeartsCalculator.refillCostGems;
          final canBuyFreeze =
              !state.isBusy &&
              progress.streakFreezes < StreakService.maxFreezes &&
              progress.gems >= StreakService.freezeCostGems;

          return Padding(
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
                    const GameIcon(kind: GameIconKind.gem, size: 32),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Text(
                        l10n.progressGemsTitle(progress.gems),
                        style: context.textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  l10n.progressGemsSubtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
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
                const SizedBox(height: AppSpacing.l),
                AppButton(
                  label: l10n.progressRefillHearts,
                  onPressed: canRefill
                      ? () => context.read<ProgressCubit>().refillHearts()
                      : null,
                ),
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
