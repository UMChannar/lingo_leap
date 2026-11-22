import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class StartBubble extends StatelessWidget {
  const StartBubble({
    required this.palette,
    required this.isStarted,
    super.key,
  });

  final UnitPalette palette;
  final bool isStarted;

  static const double _verticalPadding = 8;
  static const double _horizontalPadding = 14;
  static const double _shadowOffset = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final course = context.courseColors;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: course.raisedSurface,
          borderRadius: BorderRadius.circular(AppRadius.m),
          border: Border.all(color: context.colors.outlineVariant, width: 2),
          boxShadow: [
            BoxShadow(
              color: course.bubbleShadow,
              offset: const Offset(0, _shadowOffset),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _horizontalPadding,
            vertical: _verticalPadding,
          ),
          child: Text(
            isStarted ? l10n.pathJumpBackIn : l10n.pathStart,
            style: context.textTheme.titleSmall?.copyWith(
              color: palette.bubbleText,
            ),
          ),
        ),
      ),
    );
  }
}
