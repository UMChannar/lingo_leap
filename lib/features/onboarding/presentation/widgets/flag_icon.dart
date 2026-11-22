import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_colors.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/flag_stripes.dart';

class FlagIcon extends StatelessWidget {
  const FlagIcon({required this.language, super.key});

  final CourseLanguage language;

  static const double _width = 40;
  static const double _height = 28;
  static const double _sunSize = 15.4;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.flag),
        child: SizedBox(
          width: _width,
          height: _height,
          child: switch (language) {
            CourseLanguage.spanish => const FlagStripes(
              axis: Axis.vertical,
              colors: [
                AppColors.flagRed,
                AppColors.flagYellow,
                AppColors.flagRed,
              ],
              flex: [1, 2, 1],
            ),
            CourseLanguage.french => const FlagStripes(
              axis: Axis.horizontal,
              colors: [
                AppColors.flagBlue,
                AppColors.flagWhite,
                AppColors.flagRed,
              ],
            ),
            CourseLanguage.german => const FlagStripes(
              axis: Axis.vertical,
              colors: [
                AppColors.flagInk,
                AppColors.flagRed,
                AppColors.flagYellow,
              ],
            ),
            CourseLanguage.italian => const FlagStripes(
              axis: Axis.horizontal,
              colors: [
                AppColors.flagGreen,
                AppColors.flagWhite,
                AppColors.flagRed,
              ],
            ),
            CourseLanguage.japanese => const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.flagWhite,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.flagBorder),
                ),
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.flag)),
              ),
              child: Center(
                child: SizedBox(
                  width: _sunSize,
                  height: _sunSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.flagRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}
