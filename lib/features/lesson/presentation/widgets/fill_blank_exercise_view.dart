import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';

class FillBlankExerciseView extends StatelessWidget {
  const FillBlankExerciseView({
    required this.exercise,
    required this.selectedOption,
    required this.enabled,
    required this.onOptionSelected,
    super.key,
  });

  final FillBlankExercise exercise;
  final String? selectedOption;
  final bool enabled;
  final ValueChanged<String> onOptionSelected;

  static const String _blankToken = '___';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonFillBlankInstruction,
          style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const HopMascot(width: 64, gaze: HopGaze.right, decorative: true),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.l),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: colors.outlineVariant, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BlankPromptText(
                      prompt: exercise.prompt,
                      selectedOption: selectedOption,
                    ),
                    if (exercise.translation.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        exercise.translation,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        for (var i = 0; i < exercise.options.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.m),
          AppChoiceCard(
            selected: selectedOption == exercise.options[i],
            enabled: enabled,
            onTap: () => onOptionSelected(exercise.options[i]),
            child: Center(
              child: Text(
                exercise.options[i],
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: selectedOption == exercise.options[i]
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BlankPromptText extends StatelessWidget {
  const _BlankPromptText({required this.prompt, required this.selectedOption});

  final String prompt;
  final String? selectedOption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final baseStyle = textTheme.titleLarge?.copyWith(color: colors.onSurface);
    final parts = prompt.split(FillBlankExerciseView._blankToken);

    if (parts.length < 2) {
      return Text(prompt, style: baseStyle);
    }

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (parts[i].isNotEmpty) TextSpan(text: parts[i]),
            if (i < parts.length - 1)
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selectedOption != null
                        ? colors.primaryContainer
                        : colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.tile),
                    border: Border.all(
                      color: selectedOption != null
                          ? colors.primary
                          : colors.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    selectedOption ?? '     ',
                    style: textTheme.titleMedium?.copyWith(
                      color: selectedOption != null
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
