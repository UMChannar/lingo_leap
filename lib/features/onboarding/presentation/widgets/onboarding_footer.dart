import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';

class OnboardingFooter extends StatelessWidget {
  const OnboardingFooter({
    required this.step,
    required this.canContinue,
    required this.isSubmitting,
    required this.onContinue,
    required this.onSubmit,
    super.key,
  });

  final OnboardingStep step;
  final bool canContinue;
  final bool isSubmitting;
  final VoidCallback onContinue;
  final ValueChanged<bool> onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.s,
        AppSpacing.xl,
        AppSpacing.l,
      ),
      child: step.isLast
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: l10n.reminderTurnOn,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : () => onSubmit(true),
                ),
                const SizedBox(height: AppSpacing.s),
                AppButton(
                  label: l10n.reminderNotNow,
                  variant: AppButtonVariant.text,
                  onPressed: isSubmitting ? null : () => onSubmit(false),
                ),
              ],
            )
          : AppButton(
              label: l10n.continueButton,
              onPressed: canContinue ? onContinue : null,
            ),
    );
  }
}
