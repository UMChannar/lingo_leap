import 'dart:math' as math;

abstract final class PathMetrics {
  static const double nodeWidth = 70;
  static const double nodeHeight = 64;
  static const double nodeRadius = 26;
  static const double currentWidth = 76;
  static const double currentHeight = 70;
  static const double currentRadius = 28;
  static const double checkpointWidth = 78;
  static const double checkpointHeight = 70;
  static const double checkpointRadius = 22;
  static const double haloWidth = 96;
  static const double haloHeight = 90;
  static const double haloRadius = 34;

  static const double nodeGap = 20;
  static const double topPadding = 28;
  static const double bubbleGap = 10;
  static const double designWidth = 390;
  static const double mascotWidth = 104;
  static const double guidebookButtonSize = 52;
  static const double guidebookButtonRadius = 16;

  static const double checkIconSize = 30;
  static const double starIconSize = 32;
  static const double lockIconSize = 26;
  static const double trophyIconSize = 30;

  static const double evenMascotLeft = 40;
  static const double evenMascotTop = 210;
  static const double oddMascotRight = 36;
  static const double oddMascotTop = 150;

  static const List<double> offsets = [0, 58, 84, 56, 0, -56];

  static double scaleFor(double width) => math.min(1, width / designWidth);

  /// Horizontal shift of a node from the path centre. Odd units mirror.
  static double offsetFor({
    required int unitIndex,
    required int nodeIndex,
    required double scale,
  }) =>
      offsets[nodeIndex % offsets.length] * (unitIndex.isOdd ? -1 : 1) * scale;
}
