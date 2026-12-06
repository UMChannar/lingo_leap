import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';
import 'package:lingo_leap/features/course/presentation/widgets/course_chip.dart';
import 'package:lingo_leap/features/course/presentation/widgets/stat_counter.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';

class PathTopBar extends StatelessWidget {
  const PathTopBar({
    required this.course,
    required this.streakDays,
    required this.gems,
    required this.hearts,
    this.onStreakTap,
    this.onGemsTap,
    this.onHeartsTap,
    super.key,
  });

  final CourseLanguage course;
  final int streakDays;
  final int gems;
  final int hearts;
  final VoidCallback? onStreakTap;
  final VoidCallback? onGemsTap;
  final VoidCallback? onHeartsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final courseColors = context.courseColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant, width: 2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          0,
          AppSpacing.l,
          AppSpacing.m,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CourseChip(course: course),
            StatCounter(
              kind: GameIconKind.streak,
              value: streakDays,
              color: courseColors.streakText,
              semanticsLabel: l10n.pathStreakLabel(streakDays),
              onTap: onStreakTap,
            ),
            StatCounter(
              kind: GameIconKind.gem,
              value: gems,
              color: courseColors.gemText,
              semanticsLabel: l10n.pathGemsLabel(gems),
              onTap: onGemsTap,
            ),
            StatCounter(
              kind: GameIconKind.heart,
              value: hearts,
              color: courseColors.heartText,
              semanticsLabel: l10n.pathHeartsLabel(hearts),
              onTap: onHeartsTap,
            ),
          ],
        ),
      ),
    );
  }
}
