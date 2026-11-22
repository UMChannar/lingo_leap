import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_colors.dart';

@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.primaryShadow,
    required this.link,
    required this.progressShadow,
    required this.streak,
    required this.streakShadow,
    required this.gem,
    required this.gemShadow,
    required this.gemText,
    required this.heart,
    required this.heartShadow,
    required this.sun,
    required this.sunShadow,
    required this.unit2,
    required this.unit2Shadow,
    required this.unit2Text,
    required this.unit3,
    required this.unit3Shadow,
    required this.mascotBody,
    required this.mascotBelly,
    required this.mascotCheek,
    required this.mascotInk,
    required this.onAccent,
    required this.navActiveBorder,
  });

  final Color primaryShadow;
  final Color link;
  final Color progressShadow;
  final Color streak;
  final Color streakShadow;
  final Color gem;
  final Color gemShadow;
  final Color gemText;
  final Color heart;
  final Color heartShadow;
  final Color sun;
  final Color sunShadow;
  final Color unit2;
  final Color unit2Shadow;

  /// Readable purple for text on the page background (light / dark).
  final Color unit2Text;
  final Color unit3;
  final Color unit3Shadow;
  final Color mascotBody;
  final Color mascotBelly;
  final Color mascotCheek;
  final Color mascotInk;
  final Color onAccent;
  final Color navActiveBorder;

  static const GameColors light = GameColors(
    primaryShadow: AppColors.lightPrimaryShadow,
    link: AppColors.lightLink,
    progressShadow: AppColors.lightProgressShadow,
    streak: AppColors.streak,
    streakShadow: AppColors.streakShadow,
    gem: AppColors.gem,
    gemShadow: AppColors.gemShadow,
    gemText: AppColors.lightGemText,
    heart: AppColors.heart,
    heartShadow: AppColors.heartShadow,
    sun: AppColors.sun,
    sunShadow: AppColors.sunShadow,
    unit2: AppColors.unit2,
    unit2Shadow: AppColors.unit2Shadow,
    unit2Text: AppColors.lightUnit2Text,
    unit3: AppColors.unit3,
    unit3Shadow: AppColors.unit3Shadow,
    mascotBody: AppColors.lightMascotBody,
    mascotBelly: AppColors.lightMascotBelly,
    mascotCheek: AppColors.mascotCheek,
    mascotInk: AppColors.mascotInk,
    onAccent: AppColors.white,
    navActiveBorder: AppColors.navActiveBorderLight,
  );

  static const GameColors dark = GameColors(
    primaryShadow: AppColors.darkPrimaryShadow,
    link: AppColors.darkLink,
    progressShadow: AppColors.darkProgressShadow,
    streak: AppColors.streak,
    streakShadow: AppColors.streakShadow,
    gem: AppColors.gem,
    gemShadow: AppColors.gemShadow,
    gemText: AppColors.darkGemText,
    heart: AppColors.heart,
    heartShadow: AppColors.heartShadow,
    sun: AppColors.sun,
    sunShadow: AppColors.sunShadow,
    unit2: AppColors.unit2,
    unit2Shadow: AppColors.unit2Shadow,
    unit2Text: AppColors.darkUnit2Text,
    unit3: AppColors.unit3,
    unit3Shadow: AppColors.unit3Shadow,
    mascotBody: AppColors.darkMascotBody,
    mascotBelly: AppColors.darkMascotBelly,
    mascotCheek: AppColors.mascotCheek,
    mascotInk: AppColors.mascotInk,
    onAccent: AppColors.white,
    navActiveBorder: AppColors.darkPrimaryShadow,
  );

  @override
  GameColors copyWith({
    Color? primaryShadow,
    Color? link,
    Color? progressShadow,
    Color? streak,
    Color? streakShadow,
    Color? gem,
    Color? gemShadow,
    Color? gemText,
    Color? heart,
    Color? heartShadow,
    Color? sun,
    Color? sunShadow,
    Color? unit2,
    Color? unit2Shadow,
    Color? unit2Text,
    Color? unit3,
    Color? unit3Shadow,
    Color? mascotBody,
    Color? mascotBelly,
    Color? mascotCheek,
    Color? mascotInk,
    Color? onAccent,
    Color? navActiveBorder,
  }) {
    return GameColors(
      primaryShadow: primaryShadow ?? this.primaryShadow,
      link: link ?? this.link,
      progressShadow: progressShadow ?? this.progressShadow,
      streak: streak ?? this.streak,
      streakShadow: streakShadow ?? this.streakShadow,
      gem: gem ?? this.gem,
      gemShadow: gemShadow ?? this.gemShadow,
      gemText: gemText ?? this.gemText,
      heart: heart ?? this.heart,
      heartShadow: heartShadow ?? this.heartShadow,
      sun: sun ?? this.sun,
      sunShadow: sunShadow ?? this.sunShadow,
      unit2: unit2 ?? this.unit2,
      unit2Shadow: unit2Shadow ?? this.unit2Shadow,
      unit2Text: unit2Text ?? this.unit2Text,
      unit3: unit3 ?? this.unit3,
      unit3Shadow: unit3Shadow ?? this.unit3Shadow,
      mascotBody: mascotBody ?? this.mascotBody,
      mascotBelly: mascotBelly ?? this.mascotBelly,
      mascotCheek: mascotCheek ?? this.mascotCheek,
      mascotInk: mascotInk ?? this.mascotInk,
      onAccent: onAccent ?? this.onAccent,
      navActiveBorder: navActiveBorder ?? this.navActiveBorder,
    );
  }

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) {
    if (other is! GameColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return GameColors(
      primaryShadow: mix(primaryShadow, other.primaryShadow),
      link: mix(link, other.link),
      progressShadow: mix(progressShadow, other.progressShadow),
      streak: mix(streak, other.streak),
      streakShadow: mix(streakShadow, other.streakShadow),
      gem: mix(gem, other.gem),
      gemShadow: mix(gemShadow, other.gemShadow),
      gemText: mix(gemText, other.gemText),
      heart: mix(heart, other.heart),
      heartShadow: mix(heartShadow, other.heartShadow),
      sun: mix(sun, other.sun),
      sunShadow: mix(sunShadow, other.sunShadow),
      unit2: mix(unit2, other.unit2),
      unit2Shadow: mix(unit2Shadow, other.unit2Shadow),
      unit2Text: mix(unit2Text, other.unit2Text),
      unit3: mix(unit3, other.unit3),
      unit3Shadow: mix(unit3Shadow, other.unit3Shadow),
      mascotBody: mix(mascotBody, other.mascotBody),
      mascotBelly: mix(mascotBelly, other.mascotBelly),
      mascotCheek: mix(mascotCheek, other.mascotCheek),
      mascotInk: mix(mascotInk, other.mascotInk),
      onAccent: mix(onAccent, other.onAccent),
      navActiveBorder: mix(navActiveBorder, other.navActiveBorder),
    );
  }
}
