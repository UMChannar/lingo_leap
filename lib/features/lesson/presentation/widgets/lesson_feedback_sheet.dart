import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';

class LessonFeedbackSheet extends StatelessWidget {
  const LessonFeedbackSheet({
    required this.result,
    required this.combo,
    required this.onContinue,
    super.key,
  });

  final AnswerResult result;
  final int combo;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lessonColors = context.lessonColors;
    final isCorrect = result.correct;
    final background = isCorrect
        ? lessonColors.correctBackground
        : lessonColors.wrongBackground;
    final foreground = isCorrect
        ? lessonColors.correctForeground
        : lessonColors.wrongForeground;

    final title = isCorrect
        ? (combo >= 3
              ? l10n.lessonFeedbackCombo(combo)
              : l10n.lessonFeedbackCorrect)
        : l10n.lessonFeedbackWrong;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.l,
              AppSpacing.xl,
              AppSpacing.l,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: foreground,
                      size: 28,
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        title,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isCorrect && result.typo && result.expected.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    '${l10n.lessonFeedbackTypo} ${result.expected}',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
                if (!isCorrect && result.expected.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    l10n.lessonFeedbackExpectedLabel,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    result.expected,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.l),
                if (isCorrect)
                  AppButton(label: l10n.lessonContinue, onPressed: onContinue)
                else
                  AppPressable(
                    color: lessonColors.wrongButton,
                    shadowColor: lessonColors.wrongButtonShadow,
                    depth: AppDepth.button,
                    radius: AppRadius.l,
                    semanticLabel: l10n.lessonContinue,
                    onPressed: onContinue,
                    child: SizedBox(
                      height: 54,
                      width: double.infinity,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Text(
                            l10n.lessonContinue,
                            style: context.textTheme.labelLarge?.copyWith(
                              color: context.gameColors.onAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
