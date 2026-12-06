import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';

class OutOfHeartsView extends StatelessWidget {
  const OutOfHeartsView({
    required this.onTryAgain,
    required this.onExit,
    super.key,
  });

  final VoidCallback onTryAgain;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const GameIcon(kind: GameIconKind.heart, size: 48),
                      const SizedBox(height: AppSpacing.m),
                      const HopMascot(width: 104, gaze: HopGaze.left),
                      const SizedBox(height: AppSpacing.l),
                      Text(
                        l10n.lessonOutOfHeartsTitle,
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        l10n.lessonOutOfHeartsMessage,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            AppButton(label: l10n.lessonTryAgain, onPressed: onTryAgain),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              label: l10n.lessonBackToPath,
              variant: AppButtonVariant.text,
              onPressed: onExit,
            ),
          ],
        ),
      ),
    );
  }
}
