import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';
import 'package:lingo_leap/features/course/domain/entities/course_unit.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_metrics.dart';

class UnitHeaderCard extends StatelessWidget {
  const UnitHeaderCard({required this.unit, required this.palette, super.key});

  final CourseUnit unit;
  final UnitPalette palette;

  static const double _shadowOffset = 5;
  static const double _iconSize = 24;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final onAccent = context.gameColors.onAccent;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              offset: const Offset(0, _shadowOffset),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl - AppSpacing.xs,
            AppSpacing.l,
            AppSpacing.l,
            AppSpacing.l,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pathUnitLabel(unit.position + 1).toUpperCase(),
                      style: textTheme.labelMedium?.copyWith(
                        letterSpacing: 1.3,
                        color: palette.label,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      unit.title,
                      style: textTheme.headlineSmall?.copyWith(color: onAccent),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              AppPressable(
                color: palette.guideButton,
                shadowColor: palette.guideButton,
                borderColor: palette.guideButtonBorder,
                depth: 0,
                radius: PathMetrics.guidebookButtonRadius,
                semanticLabel: l10n.pathOpenGuidebook,
                onPressed: () => context.pushNamed(
                  Routes.guidebookName,
                  pathParameters: {Routes.unitIdParam: unit.id},
                ),
                child: SizedBox.square(
                  dimension: PathMetrics.guidebookButtonSize,
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: _iconSize,
                    color: onAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
