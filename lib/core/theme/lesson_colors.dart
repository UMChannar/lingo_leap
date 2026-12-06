import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_colors.dart';

@immutable
class LessonColors extends ThemeExtension<LessonColors> {
  const LessonColors({
    required this.correctBackground,
    required this.correctForeground,
    required this.wrongBackground,
    required this.wrongForeground,
    required this.wrongButton,
    required this.wrongButtonShadow,
    required this.selectionBackground,
    required this.selectionBorder,
    required this.selectionShadow,
    required this.selectionForeground,
    required this.pictureGreenBg,
    required this.pictureBlueBg,
    required this.pictureAmberBg,
    required this.picturePurpleBg,
    required this.pictureTealBg,
  });

  final Color correctBackground;
  final Color correctForeground;
  final Color wrongBackground;
  final Color wrongForeground;
  final Color wrongButton;
  final Color wrongButtonShadow;
  final Color selectionBackground;
  final Color selectionBorder;
  final Color selectionShadow;
  final Color selectionForeground;
  final Color pictureGreenBg;
  final Color pictureBlueBg;
  final Color pictureAmberBg;
  final Color picturePurpleBg;
  final Color pictureTealBg;

  static const LessonColors light = LessonColors(
    correctBackground: AppColors.lightPrimaryContainer,
    correctForeground: AppColors.lightOnPrimaryContainer,
    wrongBackground: AppColors.lightWrongBackground,
    wrongForeground: AppColors.lightWrongForeground,
    wrongButton: AppColors.heart,
    wrongButtonShadow: AppColors.heartShadow,
    selectionBackground: AppColors.lightSelectionBackground,
    selectionBorder: AppColors.gem,
    selectionShadow: AppColors.gemShadow,
    selectionForeground: AppColors.lightGemText,
    pictureGreenBg: AppColors.lightPictureGreenBg,
    pictureBlueBg: AppColors.lightPictureBlueBg,
    pictureAmberBg: AppColors.lightPictureAmberBg,
    picturePurpleBg: AppColors.lightPicturePurpleBg,
    pictureTealBg: AppColors.lightPictureTealBg,
  );

  static const LessonColors dark = LessonColors(
    correctBackground: AppColors.darkPrimaryContainer,
    correctForeground: AppColors.darkOnPrimaryContainer,
    wrongBackground: AppColors.darkWrongBackground,
    wrongForeground: AppColors.darkWrongForeground,
    wrongButton: AppColors.heart,
    wrongButtonShadow: AppColors.heartShadow,
    selectionBackground: AppColors.darkSelectionBackground,
    selectionBorder: AppColors.gem,
    selectionShadow: AppColors.gemShadow,
    selectionForeground: AppColors.darkGemText,
    pictureGreenBg: AppColors.darkPictureGreenBg,
    pictureBlueBg: AppColors.darkPictureBlueBg,
    pictureAmberBg: AppColors.darkPictureAmberBg,
    picturePurpleBg: AppColors.darkPicturePurpleBg,
    pictureTealBg: AppColors.darkPictureTealBg,
  );

  @override
  LessonColors copyWith({
    Color? correctBackground,
    Color? correctForeground,
    Color? wrongBackground,
    Color? wrongForeground,
    Color? wrongButton,
    Color? wrongButtonShadow,
    Color? selectionBackground,
    Color? selectionBorder,
    Color? selectionShadow,
    Color? selectionForeground,
    Color? pictureGreenBg,
    Color? pictureBlueBg,
    Color? pictureAmberBg,
    Color? picturePurpleBg,
    Color? pictureTealBg,
  }) {
    return LessonColors(
      correctBackground: correctBackground ?? this.correctBackground,
      correctForeground: correctForeground ?? this.correctForeground,
      wrongBackground: wrongBackground ?? this.wrongBackground,
      wrongForeground: wrongForeground ?? this.wrongForeground,
      wrongButton: wrongButton ?? this.wrongButton,
      wrongButtonShadow: wrongButtonShadow ?? this.wrongButtonShadow,
      selectionBackground: selectionBackground ?? this.selectionBackground,
      selectionBorder: selectionBorder ?? this.selectionBorder,
      selectionShadow: selectionShadow ?? this.selectionShadow,
      selectionForeground: selectionForeground ?? this.selectionForeground,
      pictureGreenBg: pictureGreenBg ?? this.pictureGreenBg,
      pictureBlueBg: pictureBlueBg ?? this.pictureBlueBg,
      pictureAmberBg: pictureAmberBg ?? this.pictureAmberBg,
      picturePurpleBg: picturePurpleBg ?? this.picturePurpleBg,
      pictureTealBg: pictureTealBg ?? this.pictureTealBg,
    );
  }

  @override
  LessonColors lerp(ThemeExtension<LessonColors>? other, double t) {
    if (other is! LessonColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return LessonColors(
      correctBackground: mix(correctBackground, other.correctBackground),
      correctForeground: mix(correctForeground, other.correctForeground),
      wrongBackground: mix(wrongBackground, other.wrongBackground),
      wrongForeground: mix(wrongForeground, other.wrongForeground),
      wrongButton: mix(wrongButton, other.wrongButton),
      wrongButtonShadow: mix(wrongButtonShadow, other.wrongButtonShadow),
      selectionBackground: mix(selectionBackground, other.selectionBackground),
      selectionBorder: mix(selectionBorder, other.selectionBorder),
      selectionShadow: mix(selectionShadow, other.selectionShadow),
      selectionForeground: mix(selectionForeground, other.selectionForeground),
      pictureGreenBg: mix(pictureGreenBg, other.pictureGreenBg),
      pictureBlueBg: mix(pictureBlueBg, other.pictureBlueBg),
      pictureAmberBg: mix(pictureAmberBg, other.pictureAmberBg),
      picturePurpleBg: mix(picturePurpleBg, other.picturePurpleBg),
      pictureTealBg: mix(pictureTealBg, other.pictureTealBg),
    );
  }
}
