import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/core/widgets/speech_bubble.dart';

class MascotPrompt extends StatelessWidget {
  const MascotPrompt({
    required this.text,
    this.mascotWidth = 84,
    this.showCheeks = false,
    this.gaze = HopGaze.center,
    super.key,
  });

  final String text;
  final double mascotWidth;
  final bool showCheeks;
  final HopGaze gaze;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        HopMascot(width: mascotWidth, showCheeks: showCheeks, gaze: gaze),
        const SizedBox(width: AppSpacing.m),
        Expanded(child: SpeechBubble(text: text)),
      ],
    );
  }
}
