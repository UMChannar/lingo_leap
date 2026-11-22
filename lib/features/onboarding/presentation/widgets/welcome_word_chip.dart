import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class WelcomeWordChip extends StatelessWidget {
  const WelcomeWordChip({
    required this.text,
    required this.color,
    required this.angle,
    super.key,
  });

  final String text;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.outlineVariant, width: 2),
          borderRadius: BorderRadius.circular(AppRadius.chip),
          boxShadow: [
            BoxShadow(color: colors.outlineVariant, offset: const Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.s,
          ),
          child: Text(
            text,
            style: context.textTheme.titleSmall?.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}
