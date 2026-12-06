import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';

class SpeakExerciseView extends StatelessWidget {
  const SpeakExerciseView({
    required this.exercise,
    required this.transcript,
    required this.isListening,
    required this.speechUnavailable,
    required this.enabled,
    required this.onPlayAudio,
    required this.onMicTapped,
    required this.onSkip,
    super.key,
  });

  final SpeakExercise exercise;
  final String transcript;
  final bool isListening;
  final bool speechUnavailable;
  final bool enabled;
  final VoidCallback onPlayAudio;
  final VoidCallback onMicTapped;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final lessonColors = context.lessonColors;
    final textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonSpeakInstruction,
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
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: colors.outlineVariant, width: 2),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: onPlayAudio,
                      tooltip: l10n.lessonPlayAudio,
                      icon: Icon(
                        Icons.volume_up_rounded,
                        color: lessonColors.selectionBorder,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.answer,
                            style: textTheme.titleMedium?.copyWith(
                              color: colors.onSurface,
                            ),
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
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        AppPressable(
          color: isListening
              ? lessonColors.wrongButton
              : lessonColors.selectionBackground,
          shadowColor: isListening
              ? lessonColors.wrongButtonShadow
              : lessonColors.selectionShadow,
          borderColor: isListening
              ? lessonColors.wrongButton
              : lessonColors.selectionBorder,
          depth: enabled ? AppDepth.button : 0,
          radius: AppRadius.card,
          semanticLabel: isListening
              ? l10n.lessonSpeakListening
              : l10n.lessonSpeakTapToSpeak,
          onPressed: enabled ? onMicTapped : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l,
              vertical: AppSpacing.l,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 28,
                  color: isListening
                      ? colors.onPrimary
                      : lessonColors.selectionForeground,
                ),
                const SizedBox(width: AppSpacing.m),
                Flexible(
                  child: Text(
                    isListening
                        ? l10n.lessonSpeakListening
                        : l10n.lessonSpeakTapToSpeak,
                    textAlign: TextAlign.center,
                    style: textTheme.labelLarge?.copyWith(
                      color: isListening
                          ? colors.onPrimary
                          : lessonColors.selectionForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (transcript.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.l),
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(color: colors.outlineVariant, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.lessonSpeakTranscriptLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  transcript,
                  style: textTheme.bodyLarge?.copyWith(color: colors.onSurface),
                ),
              ],
            ),
          ),
        ],
        if (speechUnavailable) ...[
          const SizedBox(height: AppSpacing.m),
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: lessonColors.wrongBackground,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Text(
              l10n.lessonSpeakUnavailable,
              style: textTheme.bodySmall?.copyWith(
                color: lessonColors.wrongForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.l),
        Center(
          child: TextButton(
            onPressed: enabled ? onSkip : null,
            child: Text(
              l10n.lessonSpeakCantSpeak,
              style: textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
