import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';

class StatCounter extends StatelessWidget {
  const StatCounter({
    required this.kind,
    required this.value,
    required this.color,
    required this.semanticsLabel,
    this.onTap,
    super.key,
  });

  final GameIconKind kind;
  final int value;
  final Color color;
  final String semanticsLabel;
  final VoidCallback? onTap;

  static const double _height = 48;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: _height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GameIcon(kind: kind),
            const SizedBox(width: _gap),
            Text(
              '$value',
              style: context.textTheme.titleMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: onTap == null
            ? content
            : InkWell(
                borderRadius: BorderRadius.circular(AppRadius.tile),
                onTap: onTap,
                child: content,
              ),
      ),
    );
  }
}
