import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';

class AudioPlaybackControls extends StatelessWidget {
  const AudioPlaybackControls({
    required this.onPlayNormal,
    required this.onPlaySlow,
    this.enabled = true,
    super.key,
  });

  final VoidCallback onPlayNormal;
  final VoidCallback onPlaySlow;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final lessonColors = context.lessonColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AppPressable(
          color: lessonColors.selectionBorder,
          shadowColor: lessonColors.selectionShadow,
          depth: AppDepth.button,
          radius: AppRadius.card,
          semanticLabel: l10n.lessonPlayAudio,
          onPressed: enabled ? onPlayNormal : null,
          child: SizedBox(
            width: 88,
            height: 88,
            child: Icon(
              Icons.volume_up_rounded,
              size: 40,
              color: colors.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.l),
        AppPressable(
          color: lessonColors.selectionBackground,
          shadowColor: lessonColors.selectionShadow,
          borderColor: lessonColors.selectionBorder,
          depth: AppDepth.option,
          radius: AppRadius.card,
          semanticLabel: l10n.lessonPlaySlowAudio,
          onPressed: enabled ? onPlaySlow : null,
          child: SizedBox(
            width: 60,
            height: 60,
            child: Icon(
              Icons.slow_motion_video_rounded,
              size: 28,
              color: lessonColors.selectionForeground,
            ),
          ),
        ),
      ],
    );
  }
}
