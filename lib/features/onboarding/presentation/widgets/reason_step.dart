import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/two_column_row.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/mascot_prompt.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_labels.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/reason_tile.dart';

class ReasonStep extends StatelessWidget {
  const ReasonStep({
    required this.course,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final CourseLanguage course;
  final LearningReason? selected;
  final ValueChanged<LearningReason> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.gameColors;
    final tiles = {
      LearningReason.travel: (Icons.flight_takeoff, game.gem),
      LearningReason.career: (Icons.work_outline, game.unit2),
      LearningReason.school: (Icons.school_outlined, game.streak),
      LearningReason.fun: (Icons.sentiment_satisfied_alt, game.heart),
    };

    final tile = {
      for (final reason in LearningReason.values)
        reason: ReasonTile(
          label: reason.label(l10n),
          icon: tiles[reason]!.$1,
          color: tiles[reason]!.$2,
          selected: reason == selected,
          onTap: () => onSelected(reason),
        ),
    };

    return Column(
      children: [
        MascotPrompt(
          text: l10n.reasonBubble(course.label(l10n)),
          gaze: HopGaze.right,
        ),
        const SizedBox(height: AppSpacing.xl),
        TwoColumnRow(
          first: tile[LearningReason.travel]!,
          second: tile[LearningReason.career]!,
        ),
        const SizedBox(height: AppSpacing.m),
        TwoColumnRow(
          first: tile[LearningReason.school]!,
          second: tile[LearningReason.fun]!,
        ),
      ],
    );
  }
}
