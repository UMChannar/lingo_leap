import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class AppRadioIndicator extends StatelessWidget {
  const AppRadioIndicator({required this.selected, super.key});

  final bool selected;

  static const double _size = 22;
  static const double _dot = 10;
  static const double _ring = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: AppMotion.press,
        width: _size,
        height: _size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? colors.primary : colors.outline,
            width: _ring,
          ),
        ),
        child: selected
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: _dot),
              )
            : null,
      ),
    );
  }
}
