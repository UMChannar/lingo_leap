import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/audio_playback_controls.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/spanish_text_input_box.dart';

class ListenTypeExerciseView extends StatelessWidget {
  const ListenTypeExerciseView({
    required this.exercise,
    required this.text,
    required this.enabled,
    required this.onPlayNormal,
    required this.onPlaySlow,
    required this.onTextChanged,
    this.onSubmitted,
    super.key,
  });

  final ListenTypeExercise exercise;
  final String text;
  final bool enabled;
  final VoidCallback onPlayNormal;
  final VoidCallback onPlaySlow;
  final ValueChanged<String> onTextChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonListenTypeInstruction,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AudioPlaybackControls(
          onPlayNormal: onPlayNormal,
          onPlaySlow: onPlaySlow,
        ),
        const SizedBox(height: AppSpacing.xl),
        SpanishTextInputBox(
          value: text,
          enabled: enabled,
          onChanged: onTextChanged,
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}
