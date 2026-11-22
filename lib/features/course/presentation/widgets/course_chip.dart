import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/flag_icon.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_labels.dart';

class CourseChip extends StatelessWidget {
  const CourseChip({required this.course, super.key});

  final CourseLanguage course;

  static const double _height = 44;
  static const double _horizontalPadding = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Semantics(
      container: true,
      label: l10n.pathCourseChipLabel(course.label(l10n)),
      child: ExcludeSemantics(
        child: Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
          decoration: BoxDecoration(
            color: context.courseColors.raisedSurface,
            borderRadius: BorderRadius.circular(AppRadius.m),
            border: Border.all(color: colors.outlineVariant, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FlagIcon(language: course, size: FlagIcon.compactSize),
              const SizedBox(width: AppSpacing.s),
              Text(
                course.targetLanguageCode,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
