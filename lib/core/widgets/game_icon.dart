import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/game_icon_painter.dart';

enum GameIconKind { streak, gem, heart }

class GameIcon extends StatelessWidget {
  const GameIcon({required this.kind, this.size = 24, super.key});

  final GameIconKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final game = context.gameColors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: GameIconPainter(
            kind: kind,
            primary: switch (kind) {
              GameIconKind.streak => game.streak,
              GameIconKind.gem => game.gem,
              GameIconKind.heart => game.heart,
            },
            secondary: game.gemShadow,
          ),
        ),
      ),
    );
  }
}
