import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_progress_bar.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';

class LessonTopBar extends StatelessWidget {
  const LessonTopBar({
    required this.progress,
    required this.hearts,
    required this.onClose,
    super.key,
  });

  final double progress;
  final int hearts;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = (progress * 100).round().clamp(0, 100);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s,
        AppSpacing.s,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            tooltip: l10n.lessonClose,
            icon: Icon(
              Icons.close_rounded,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppProgressBar(
              value: progress,
              semanticsLabel: l10n.lessonProgressLabel(percent),
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Semantics(
            label: l10n.pathHeartsLabel(hearts),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GameIcon(kind: GameIconKind.heart, size: 24),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '$hearts',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.courseColors.heartText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
