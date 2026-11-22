import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/level_option_card.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/mascot_prompt.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_labels.dart';

class LevelStep extends StatelessWidget {
  const LevelStep({
    required this.course,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final CourseLanguage course;
  final StartLevel selected;
  final ValueChanged<StartLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MascotPrompt(text: l10n.levelBubble),
        const SizedBox(height: AppSpacing.xl),
        LevelOptionCard(
          icon: Icons.bookmark_outline,
          color: colors.primary,
          shadowColor: game.primaryShadow,
          title: l10n.levelScratchTitle,
          subtitle: l10n.levelScratchSubtitle(course.label(l10n)),
          selected: selected == StartLevel.scratch,
          enabled: StartLevel.scratch.isAvailable,
          onTap: () => onSelected(StartLevel.scratch),
        ),
        const SizedBox(height: AppSpacing.m),
        LevelOptionCard(
          icon: Icons.track_changes,
          color: game.unit2,
          shadowColor: game.unit2Shadow,
          title: l10n.levelPlacementTitle,
          subtitle: l10n.levelPlacementSubtitle,
          selected: selected == StartLevel.placement,
          enabled: StartLevel.placement.isAvailable,
          onTap: () => onSelected(StartLevel.placement),
        ),
      ],
    );
  }
}
