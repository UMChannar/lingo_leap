import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/course_colors.dart';
import 'package:lingo_leap/core/theme/game_colors.dart';
import 'package:lingo_leap/core/theme/lesson_colors.dart';

extension ContextTheme on BuildContext {
  GameColors get gameColors => Theme.of(this).extension<GameColors>()!;
  CourseColors get courseColors => Theme.of(this).extension<CourseColors>()!;
  LessonColors get lessonColors => Theme.of(this).extension<LessonColors>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
