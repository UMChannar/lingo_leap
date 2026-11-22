import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';

class AppChoiceCard extends StatelessWidget {
  const AppChoiceCard({
    required this.selected,
    required this.child,
    this.enabled = true,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.l),
    this.radius = AppRadius.card,
    super.key,
  });

  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Color face;
    final Color border;
    final Color shadow;
    if (!enabled) {
      face = colors.surfaceContainerLow;
      border = colors.outlineVariant;
      shadow = colors.outlineVariant;
    } else if (selected) {
      face = colors.primaryContainer;
      border = colors.primary;
      shadow = colors.primary;
    } else {
      face = colors.surface;
      border = colors.outlineVariant;
      shadow = colors.outlineVariant;
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      child: AppPressable(
        color: face,
        shadowColor: shadow,
        borderColor: border,
        depth: enabled ? AppDepth.option : 0,
        radius: radius,
        selected: selected,
        onPressed: enabled ? onTap : null,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
