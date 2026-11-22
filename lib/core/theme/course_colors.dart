import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_colors.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';

@immutable
class CourseColors extends ThemeExtension<CourseColors> {
  const CourseColors({
    required this.unit1,
    required this.unit2,
    required this.unit3,
    required this.lockedFill,
    required this.lockedShadow,
    required this.lockedIcon,
    required this.raisedSurface,
    required this.bubbleShadow,
    required this.streakText,
    required this.gemText,
    required this.heartText,
    required this.tipBackground,
    required this.tipTitle,
    required this.tipBody,
    required this.tipCard,
  });

  final UnitPalette unit1;
  final UnitPalette unit2;
  final UnitPalette unit3;
  final Color lockedFill;
  final Color lockedShadow;
  final Color lockedIcon;

  /// Background of the course chip and the START bubble.
  final Color raisedSurface;
  final Color bubbleShadow;
  final Color streakText;
  final Color gemText;
  final Color heartText;
  final Color tipBackground;
  final Color tipTitle;
  final Color tipBody;
  final Color tipCard;

  static const UnitPalette _unit1Light = UnitPalette(
    fill: AppColors.lightPrimary,
    shadow: AppColors.lightPrimaryShadow,
    label: AppColors.lightPrimaryContainer,
    guideButton: AppColors.lightProgressShadow,
    guideButtonBorder: AppColors.unit1GuideBorder,
    halo: AppColors.lightPrimaryContainer,
    bubbleText: AppColors.lightPrimaryShadow,
  );

  static const UnitPalette _unit2Light = UnitPalette(
    fill: AppColors.unit2,
    shadow: AppColors.unit2Shadow,
    label: AppColors.unit2Label,
    guideButton: AppColors.unit2GuideButton,
    guideButtonBorder: AppColors.unit2GuideBorder,
    halo: AppColors.unit2Label,
    bubbleText: AppColors.lightUnit2Text,
  );

  static const UnitPalette _unit3Light = UnitPalette(
    fill: AppColors.unit3,
    shadow: AppColors.unit3Shadow,
    label: AppColors.unit3Label,
    guideButton: AppColors.unit3GuideButton,
    guideButtonBorder: AppColors.unit3GuideBorder,
    halo: AppColors.unit3Label,
    bubbleText: AppColors.unit3Shadow,
  );

  static const CourseColors light = CourseColors(
    unit1: _unit1Light,
    unit2: _unit2Light,
    unit3: _unit3Light,
    lockedFill: AppColors.lightOutlineVariant,
    lockedShadow: AppColors.lightLockedShadow,
    lockedIcon: AppColors.lightLockedIcon,
    raisedSurface: AppColors.lightSurface,
    bubbleShadow: AppColors.lightOutlineVariant,
    streakText: AppColors.streakShadow,
    gemText: AppColors.gemShadow,
    heartText: AppColors.heartShadow,
    tipBackground: AppColors.lightTipBackground,
    tipTitle: AppColors.lightTipTitle,
    tipBody: AppColors.lightTipBody,
    tipCard: AppColors.white,
  );

  static const CourseColors dark = CourseColors(
    unit1: UnitPalette(
      fill: AppColors.lightPrimary,
      shadow: AppColors.lightPrimaryShadow,
      label: AppColors.lightPrimaryContainer,
      guideButton: AppColors.lightProgressShadow,
      guideButtonBorder: AppColors.unit1GuideBorder,
      halo: AppColors.darkPrimaryContainer,
      bubbleText: AppColors.darkOnPrimaryContainer,
    ),
    unit2: UnitPalette(
      fill: AppColors.unit2,
      shadow: AppColors.unit2Shadow,
      label: AppColors.unit2Label,
      guideButton: AppColors.unit2GuideButton,
      guideButtonBorder: AppColors.unit2GuideBorder,
      halo: AppColors.darkUnit2Halo,
      bubbleText: AppColors.darkUnit2Text,
    ),
    unit3: UnitPalette(
      fill: AppColors.unit3,
      shadow: AppColors.unit3Shadow,
      label: AppColors.unit3Label,
      guideButton: AppColors.unit3GuideButton,
      guideButtonBorder: AppColors.unit3GuideBorder,
      halo: AppColors.darkUnit3Halo,
      bubbleText: AppColors.darkUnit3Text,
    ),
    lockedFill: AppColors.darkOutlineVariant,
    lockedShadow: AppColors.darkLockedShadow,
    lockedIcon: AppColors.darkOutline,
    raisedSurface: AppColors.darkSurfaceContainer,
    bubbleShadow: AppColors.transparent,
    streakText: AppColors.darkStreakText,
    gemText: AppColors.darkGemText,
    heartText: AppColors.darkHeartText,
    tipBackground: AppColors.darkTipBackground,
    tipTitle: AppColors.sun,
    tipBody: AppColors.darkTipBody,
    tipCard: AppColors.darkSurface,
  );

  @override
  CourseColors copyWith({
    UnitPalette? unit1,
    UnitPalette? unit2,
    UnitPalette? unit3,
    Color? lockedFill,
    Color? lockedShadow,
    Color? lockedIcon,
    Color? raisedSurface,
    Color? bubbleShadow,
    Color? streakText,
    Color? gemText,
    Color? heartText,
    Color? tipBackground,
    Color? tipTitle,
    Color? tipBody,
    Color? tipCard,
  }) {
    return CourseColors(
      unit1: unit1 ?? this.unit1,
      unit2: unit2 ?? this.unit2,
      unit3: unit3 ?? this.unit3,
      lockedFill: lockedFill ?? this.lockedFill,
      lockedShadow: lockedShadow ?? this.lockedShadow,
      lockedIcon: lockedIcon ?? this.lockedIcon,
      raisedSurface: raisedSurface ?? this.raisedSurface,
      bubbleShadow: bubbleShadow ?? this.bubbleShadow,
      streakText: streakText ?? this.streakText,
      gemText: gemText ?? this.gemText,
      heartText: heartText ?? this.heartText,
      tipBackground: tipBackground ?? this.tipBackground,
      tipTitle: tipTitle ?? this.tipTitle,
      tipBody: tipBody ?? this.tipBody,
      tipCard: tipCard ?? this.tipCard,
    );
  }

  @override
  CourseColors lerp(ThemeExtension<CourseColors>? other, double t) {
    if (other is! CourseColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return CourseColors(
      unit1: UnitPalette.lerp(unit1, other.unit1, t),
      unit2: UnitPalette.lerp(unit2, other.unit2, t),
      unit3: UnitPalette.lerp(unit3, other.unit3, t),
      lockedFill: mix(lockedFill, other.lockedFill),
      lockedShadow: mix(lockedShadow, other.lockedShadow),
      lockedIcon: mix(lockedIcon, other.lockedIcon),
      raisedSurface: mix(raisedSurface, other.raisedSurface),
      bubbleShadow: mix(bubbleShadow, other.bubbleShadow),
      streakText: mix(streakText, other.streakText),
      gemText: mix(gemText, other.gemText),
      heartText: mix(heartText, other.heartText),
      tipBackground: mix(tipBackground, other.tipBackground),
      tipTitle: mix(tipTitle, other.tipTitle),
      tipBody: mix(tipBody, other.tipBody),
      tipCard: mix(tipCard, other.tipCard),
    );
  }
}
