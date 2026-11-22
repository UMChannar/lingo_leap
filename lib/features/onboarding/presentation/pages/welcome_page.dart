import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/welcome_word_chip.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  static const double _degree = math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.gameColors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: AppSpacing.m,
                        runSpacing: AppSpacing.s,
                        children: [
                          WelcomeWordChip(
                            text: l10n.welcomeChipOne,
                            color: game.link,
                            angle: -8 * _degree,
                          ),
                          WelcomeWordChip(
                            text: l10n.welcomeChipTwo,
                            color: game.unit2Text,
                            angle: 7 * _degree,
                          ),
                          WelcomeWordChip(
                            text: l10n.welcomeChipThree,
                            color: game.gemText,
                            angle: -5 * _degree,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const HopMascot(width: 220, showCheeks: true),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        l10n.welcomeWordmark,
                        textAlign: TextAlign.center,
                        style: context.textTheme.displayLarge?.copyWith(
                          color: game.link,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        l10n.welcomeSubtitle,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.s,
                AppSpacing.xl,
                AppSpacing.l,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: l10n.welcomeGetStarted,
                    onPressed: () => context.go(Routes.onboarding),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  AppButton(
                    label: l10n.welcomeHaveAccount,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.accountComingSoon)),
                      ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
