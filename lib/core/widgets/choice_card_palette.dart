import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

@immutable
class ChoiceCardPalette {
  const ChoiceCardPalette({required this.title, required this.secondary});

  factory ChoiceCardPalette.of(
    BuildContext context, {
    required bool selected,
    bool enabled = true,
  }) {
    final colors = context.colors;
    if (!enabled) {
      return ChoiceCardPalette(
        title: colors.onSurfaceVariant,
        secondary: colors.onSurfaceVariant,
      );
    }
    if (selected) {
      return ChoiceCardPalette(
        title: colors.onPrimaryContainer,
        secondary: context.gameColors.link,
      );
    }
    return ChoiceCardPalette(
      title: colors.onSurface,
      secondary: colors.onSurfaceVariant,
    );
  }

  final Color title;
  final Color secondary;
}
