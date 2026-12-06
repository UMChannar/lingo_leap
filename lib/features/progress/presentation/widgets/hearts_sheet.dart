import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_state.dart';

Future<void> showHeartsSheet(BuildContext context, ProgressCubit cubit) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => BlocProvider<ProgressCubit>.value(
      value: cubit,
      child: const _HeartsSheetContent(),
    ),
  );
}

class _HeartsSheetContent extends StatelessWidget {
  const _HeartsSheetContent();

  String _formatCountdown(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }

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

          final isFull = progress.hearts >= HeartsCalculator.maxHearts;
          final canRefill =
              !state.isBusy &&
              !isFull &&
              progress.gems >= HeartsCalculator.refillCostGems;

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
                    const GameIcon(kind: GameIconKind.heart, size: 32),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Text(
                        l10n.progressHeartsTitle(progress.hearts),
                        style: context.textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < HeartsCalculator.maxHearts; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.s),
                      Opacity(
                        opacity: i < progress.hearts ? 1.0 : 0.25,
                        child: const GameIcon(
                          kind: GameIconKind.heart,
                          size: 30,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  isFull
                      ? l10n.progressHeartsFull
                      : state.nextHeartIn != null
                      ? l10n.progressHeartsNextRegen(
                          _formatCountdown(state.nextHeartIn!),
                        )
                      : l10n.progressOutOfHeartsBanner,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (state.actionFailure != null) ...[
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    state.actionFailure!.message,
                    textAlign: TextAlign.center,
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
              ],
            ),
          );
        },
      ),
    );
  }
}
