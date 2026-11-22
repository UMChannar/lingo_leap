import 'package:flutter/material.dart';

class FlagStripes extends StatelessWidget {
  const FlagStripes({
    required this.axis,
    required this.colors,
    this.flex,
    super.key,
  });

  /// Direction the stripes are laid out in: vertical stacks them top to bottom.
  final Axis axis;
  final List<Color> colors;
  final List<int>? flex;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (var i = 0; i < colors.length; i++)
        Expanded(
          flex: flex?[i] ?? 1,
          child: ColoredBox(color: colors[i]),
        ),
    ];
    // Stretch so each childless ColoredBox fills the cross axis; without it the
    // stripes collapse to zero width/height and the flag renders blank.
    return axis == Axis.vertical
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
  }
}
