import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/core/widgets/app_radio_indicator.dart';
import 'package:lingo_leap/core/widgets/choice_card_palette.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/mascot_prompt.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_labels.dart';

class DailyGoalStep extends StatelessWidget {
  const DailyGoalStep({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final DailyGoal selected;
  final ValueChanged<DailyGoal> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MascotPrompt(text: l10n.goalBubble, mascotWidth: 96, showCheeks: true),
        const SizedBox(height: AppSpacing.xl),
        for (final goal in DailyGoal.values) ...[
          AppChoiceCard(
            selected: goal == selected,
            onTap: () => onSelected(goal),
            child: Row(
              children: [
                AppRadioIndicator(selected: goal == selected),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    goal.title(l10n),
                    style: context.textTheme.titleMedium?.copyWith(
                      color: ChoiceCardPalette.of(
                        context,
                        selected: goal == selected,
                      ).title,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Text(
                  goal.tag(l10n),
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: goal == selected ? FontWeight.w800 : null,
                    color: goal == selected
                        ? context.gameColors.link
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
        ],
        const SizedBox(height: AppSpacing.s),
        Text(
          l10n.goalFootnote,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
