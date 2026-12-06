import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/core/widgets/speech_bubble.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/spanish_text_input_box.dart';

class TypeTranslateExerciseView extends StatelessWidget {
  const TypeTranslateExerciseView({
    required this.exercise,
    required this.text,
    required this.enabled,
    required this.onTextChanged,
    this.onSubmitted,
    super.key,
  });

  final TypeTranslateExercise exercise;
  final String text;
  final bool enabled;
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
          l10n.lessonTypeTranslateInstruction,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const HopMascot(width: 64, gaze: HopGaze.right, decorative: true),
            const SizedBox(width: AppSpacing.m),
            Expanded(child: SpeechBubble(text: exercise.prompt)),
          ],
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
