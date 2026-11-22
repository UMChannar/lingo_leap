import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_colors.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/core/widgets/flag_stripes.dart';

class FlagIcon extends StatelessWidget {
  const FlagIcon({required this.language, this.size = defaultSize, super.key});

  final CourseLanguage language;

  /// Rendered size; corner radius and the Japanese sun scale with the width.
  final Size size;

  static const Size defaultSize = Size(40, 28);
  static const Size compactSize = Size(26, 18);
  static const double _sunRatio = 15.4 / 40;

  @override
  Widget build(BuildContext context) {
    final scale = size.width / defaultSize.width;
    final radius = AppRadius.flag * scale;
    final sunSize = size.width * _sunRatio;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: size.width,
          height: size.height,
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
            CourseLanguage.japanese => DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.flagWhite,
                border: const Border.fromBorderSide(
                  BorderSide(color: AppColors.flagBorder),
                ),
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Center(
                child: SizedBox(
                  width: sunSize,
                  height: sunSize,
                  child: const DecoratedBox(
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
