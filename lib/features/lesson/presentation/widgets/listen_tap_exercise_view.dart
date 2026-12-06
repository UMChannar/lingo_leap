import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/audio_playback_controls.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/word_tile.dart';

class ListenTapExerciseView extends StatelessWidget {
  const ListenTapExerciseView({
    required this.exercise,
    required this.selectedIndices,
    required this.enabled,
    required this.onPlayNormal,
    required this.onPlaySlow,
    required this.onBankTileTapped,
    required this.onAnswerTileRemoved,
    super.key,
  });

  final ListenTapExercise exercise;
  final List<int> selectedIndices;
  final bool enabled;
  final VoidCallback onPlayNormal;
  final VoidCallback onPlaySlow;
  final ValueChanged<int> onBankTileTapped;
  final ValueChanged<int> onAnswerTileRemoved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final usedSet = selectedIndices.toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonListenTapInstruction,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AudioPlaybackControls(
          onPlayNormal: onPlayNormal,
          onPlaySlow: onPlaySlow,
        ),
        const SizedBox(height: AppSpacing.xl),
        AnimatedContainer(
          duration: AppMotion.transition,
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: selectedIndices.isEmpty
                  ? colors.outlineVariant
                  : colors.primary,
              width: 2,
            ),
          ),
          child: selectedIndices.isEmpty
              ? Center(
                  child: Text(
                    l10n.lessonWordBankPlaceholder,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              : Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    for (var i = 0; i < selectedIndices.length; i++)
                      WordTile(
                        key: ValueKey('listen_answer_${selectedIndices[i]}'),
                        label: exercise.tiles[selectedIndices[i]],
                        onTap: enabled ? () => onAnswerTileRemoved(i) : null,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.m,
          children: [
            for (var i = 0; i < exercise.tiles.length; i++)
              WordTile(
                key: ValueKey('listen_bank_$i'),
                label: exercise.tiles[i],
                ghost: usedSet.contains(i),
                onTap: enabled && !usedSet.contains(i)
                    ? () => onBankTileTapped(i)
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}
