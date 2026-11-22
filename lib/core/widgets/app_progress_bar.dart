import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    required this.value,
    required this.semanticsLabel,
    super.key,
  });

  final double value;
  final String semanticsLabel;

  static const double _height = 16;
  static const double _strip = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final clamped = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: _height,
            child: ColoredBox(
              color: colors.outlineVariant,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: AppMotion.transition,
                      curve: Curves.easeOut,
                      width: constraints.maxWidth * clamped,
                      height: _height,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          height: _strip,
                          width: double.infinity,
                          child: ColoredBox(
                            color: context.gameColors.progressShadow,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
