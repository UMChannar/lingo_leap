import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:lingo_leap/features/course/presentation/widgets/guidebook_close_button.dart';
import 'package:lingo_leap/features/course/presentation/widgets/unit_palette_resolver.dart';

class GuidebookHeader extends StatelessWidget {
  const GuidebookHeader({required this.guidebook, super.key});

  final UnitGuidebook guidebook;

  @override
  Widget build(BuildContext context) {
    final palette = guidebook.color.paletteOf(context.courseColors);
    final textTheme = context.textTheme;
    final onAccent = context.gameColors.onAccent;
    return ColoredBox(
      color: palette.fill,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GuidebookCloseButton(color: onAccent),
                const SizedBox(height: AppSpacing.s),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n
                            .guidebookUnitLabel(guidebook.unitNumber)
                            .toUpperCase(),
                        style: textTheme.labelMedium?.copyWith(
                          letterSpacing: 1.3,
                          color: palette.label,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        guidebook.unitTitle,
                        style: textTheme.headlineMedium?.copyWith(
                          color: onAccent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        guidebook.unitDescription,
                        style: textTheme.bodyLarge?.copyWith(color: onAccent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
