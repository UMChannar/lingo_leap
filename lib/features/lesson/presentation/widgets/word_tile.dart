import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';

class WordTile extends StatelessWidget {
  const WordTile({
    required this.label,
    this.onTap,
    this.ghost = false,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool ghost;

  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.l,
    vertical: AppSpacing.m,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (ghost) {
      return ExcludeSemantics(
        child: Container(
          padding: _padding,
          margin: const EdgeInsets.only(top: AppDepth.tile),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            border: Border.all(color: colors.outlineVariant, width: 2),
          ),
          child: Opacity(
            opacity: 0,
            child: Text(label, style: context.textTheme.bodyLarge),
          ),
        ),
      );
    }

    return AppPressable(
      color: colors.surface,
      shadowColor: colors.outlineVariant,
      borderColor: colors.outlineVariant,
      depth: AppDepth.tile,
      radius: AppRadius.chip,
      onPressed: onTap,
      semanticLabel: label,
      child: Padding(
        padding: _padding,
        child: ExcludeSemantics(
          child: Text(
            label,
            style: context.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
