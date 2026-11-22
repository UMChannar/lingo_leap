import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_progress_bar.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';

class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({required this.step, required this.onBack, super.key});

  final OnboardingStep step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.s,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: l10n.onboardingBack,
            icon: Icon(Icons.chevron_left, color: context.colors.outline),
          ),
          Expanded(
            child: AppProgressBar(
              value: step.progress,
              semanticsLabel: l10n.onboardingStepLabel(
                step.number,
                OnboardingStep.total,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.l),
        ],
      ),
    );
  }
}
