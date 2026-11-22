import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/game_icon.dart';

class StatCounter extends StatelessWidget {
  const StatCounter({
    required this.kind,
    required this.value,
    required this.color,
    required this.semanticsLabel,
    super.key,
  });

  final GameIconKind kind;
  final int value;
  final Color color;
  final String semanticsLabel;

  static const double _height = 44;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: _height,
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
      ),
    );
  }
}
