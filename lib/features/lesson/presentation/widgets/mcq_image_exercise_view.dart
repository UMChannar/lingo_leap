import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/picture_key_art.dart';

class McqImageExerciseView extends StatelessWidget {
  const McqImageExerciseView({
    required this.exercise,
    required this.selectedOption,
    required this.enabled,
    required this.onOptionSelected,
    super.key,
  });

  final McqImageExercise exercise;
  final String? selectedOption;
  final bool enabled;
  final ValueChanged<String> onOptionSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = exercise.options;
    final rowCount = (options.length / 2).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonMcqInstruction,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Text(exercise.prompt, style: context.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xl),
        for (var row = 0; row < rowCount; row++) ...[
          if (row > 0) const SizedBox(height: AppSpacing.m),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _OptionTile(
                    optionText: options[row * 2].text,
                    picture: options[row * 2].picture,
                    selected: selectedOption == options[row * 2].text,
                    enabled: enabled,
                    onTap: () => onOptionSelected(options[row * 2].text),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                if (row * 2 + 1 < options.length)
                  Expanded(
                    child: _OptionTile(
                      optionText: options[row * 2 + 1].text,
                      picture: options[row * 2 + 1].picture,
                      selected: selectedOption == options[row * 2 + 1].text,
                      enabled: enabled,
                      onTap: () => onOptionSelected(options[row * 2 + 1].text),
                    ),
                  )
                else
                  const Spacer(),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.optionText,
    required this.picture,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String optionText;
  final PictureKey picture;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppChoiceCard(
      selected: selected,
      enabled: enabled,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.l,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PictureKeyArt(picture: picture),
          const SizedBox(height: AppSpacing.m),
          Text(
            optionText,
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
