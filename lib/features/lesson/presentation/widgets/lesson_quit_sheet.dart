import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';

Future<bool> showLessonQuitSheet(BuildContext context) async {
  final shouldQuit = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (context) => const LessonQuitSheet(),
  );
  return shouldQuit ?? false;
}

class LessonQuitSheet extends StatelessWidget {
  const LessonQuitSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final lessonColors = context.lessonColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.l,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.outlineVariant,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          const HopMascot(width: 84, gaze: HopGaze.left),
          const SizedBox(height: AppSpacing.m),
          Text(
            l10n.lessonQuitTitle,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            l10n.lessonQuitMessage,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: l10n.lessonQuitKeepLearning,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          const SizedBox(height: AppSpacing.m),
          AppPressable(
            color: lessonColors.wrongBackground,
            shadowColor: lessonColors.wrongButtonShadow,
            borderColor: lessonColors.wrongButton,
            depth: AppDepth.tile,
            radius: AppRadius.l,
            semanticLabel: l10n.lessonQuitEndSession,
            onPressed: () => Navigator.of(context).pop(true),
            child: SizedBox(
              height: 50,
              width: double.infinity,
              child: Center(
                child: ExcludeSemantics(
                  child: Text(
                    l10n.lessonQuitEndSession,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: lessonColors.wrongForeground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
