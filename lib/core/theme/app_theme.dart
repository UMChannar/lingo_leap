import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_colors.dart';
import 'package:lingo_leap/core/theme/app_text.dart';
import 'package:lingo_leap/core/theme/course_colors.dart';
import 'package:lingo_leap/core/theme/game_colors.dart';
import 'package:lingo_leap/core/theme/lesson_colors.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(
    scheme: ColorScheme.fromSeed(seedColor: AppColors.seed).copyWith(
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightOnSurface,
      onSurfaceVariant: AppColors.lightOnSurfaceVariant,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightOutlineVariant,
      surfaceContainerLow: AppColors.lightSurfaceContainerLow,
      surfaceContainer: AppColors.lightSurfaceContainer,
    ),
    game: GameColors.light,
    course: CourseColors.light,
    lesson: LessonColors.light,
  );

  static final ThemeData dark = _build(
    scheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          primaryContainer: AppColors.darkPrimaryContainer,
          onPrimaryContainer: AppColors.darkOnPrimaryContainer,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkOnSurface,
          onSurfaceVariant: AppColors.darkOnSurfaceVariant,
          outline: AppColors.darkOutline,
          outlineVariant: AppColors.darkOutlineVariant,
          surfaceContainerLow: AppColors.darkSurfaceContainerLow,
          surfaceContainer: AppColors.darkSurfaceContainer,
        ),
    game: GameColors.dark,
    course: CourseColors.dark,
    lesson: LessonColors.dark,
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required GameColors game,
    required CourseColors course,
    required LessonColors lesson,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: AppText.textTheme(scheme.onSurface),
      extensions: [game, course, lesson],
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }
}
