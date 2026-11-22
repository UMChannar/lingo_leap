import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/core/widgets/app_radio_indicator.dart';
import 'package:lingo_leap/core/widgets/choice_card_palette.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/coming_soon_tag.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/flag_icon.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/mascot_prompt.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_labels.dart';

class LanguageStep extends StatelessWidget {
  const LanguageStep({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final CourseLanguage selected;
  final ValueChanged<CourseLanguage> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MascotPrompt(text: l10n.languageBubble),
        const SizedBox(height: AppSpacing.l),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              l10n.languageForEnglishSpeakers,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        for (final language in CourseLanguage.values) ...[
          AppChoiceCard(
            selected: language == selected,
            enabled: language.isAvailable,
            onTap: () => onSelected(language),
            child: Row(
              children: [
                FlagIcon(language: language),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    language.label(l10n),
                    style: context.textTheme.titleMedium?.copyWith(
                      color: ChoiceCardPalette.of(
                        context,
                        selected: language == selected,
                        enabled: language.isAvailable,
                      ).title,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                if (language.isAvailable)
                  AppRadioIndicator(selected: language == selected)
                else
                  const Flexible(child: ComingSoonTag()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
        ],
      ],
    );
  }
}
