import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class OptionIconTile extends StatelessWidget {
  const OptionIconTile({
    required this.icon,
    required this.color,
    this.shadowColor,
    this.size = 64,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color? shadowColor;
  final double size;

  static const double _shadowDepth = 4;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          boxShadow: shadowColor == null
              ? null
              : [
                  BoxShadow(
                    color: shadowColor!,
                    offset: const Offset(0, _shadowDepth),
                  ),
                ],
        ),
        child: Icon(icon, size: size / 2, color: context.gameColors.onAccent),
      ),
    );
  }
}
