import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/game_colors.dart';

extension ContextTheme on BuildContext {
  GameColors get gameColors => Theme.of(this).extension<GameColors>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
