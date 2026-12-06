import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';

enum MatchTileVisualState { idle, selected, matched, mismatch }

class MatchPairTile extends StatelessWidget {
  const MatchPairTile({
    required this.label,
    required this.visualState,
    this.onTap,
    super.key,
  });

  final String label;
  final MatchTileVisualState visualState;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lessonColors = context.lessonColors;

    final Color face;
    final Color border;
    final Color shadow;
    final Color textColor;
    final double depth;

    switch (visualState) {
      case MatchTileVisualState.idle:
        face = colors.surface;
        border = colors.outlineVariant;
        shadow = colors.outlineVariant;
        textColor = colors.onSurface;
        depth = AppDepth.tile;
      case MatchTileVisualState.selected:
        face = lessonColors.selectionBackground;
        border = lessonColors.selectionBorder;
        shadow = lessonColors.selectionShadow;
        textColor = lessonColors.selectionForeground;
        depth = AppDepth.tile;
      case MatchTileVisualState.matched:
        face = colors.surfaceContainerLow;
        border = colors.outlineVariant;
        shadow = colors.outlineVariant;
        textColor = colors.outline;
        depth = 0;
      case MatchTileVisualState.mismatch:
        face = lessonColors.wrongBackground;
        border = lessonColors.wrongButton;
        shadow = lessonColors.wrongButtonShadow;
        textColor = lessonColors.wrongForeground;
        depth = AppDepth.tile;
    }

    final interactive = visualState != MatchTileVisualState.matched;
    return AppPressable(
      color: face,
      shadowColor: shadow,
      borderColor: border,
      depth: interactive ? depth : 0,
      radius: AppRadius.l,
      selected: visualState == MatchTileVisualState.selected,
      semanticLabel: label,
      onPressed: interactive ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.m,
          ),
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(color: textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
