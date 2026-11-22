import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/course/domain/entities/node_state.dart';
import 'package:lingo_leap/features/course/domain/entities/path_node.dart';
import 'package:lingo_leap/features/course/domain/entities/path_unit.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_metrics.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_node_entry.dart';
import 'package:lingo_leap/features/course/presentation/widgets/unit_header_card.dart';
import 'package:lingo_leap/features/course/presentation/widgets/unit_palette_resolver.dart';

class PathUnitSection extends StatelessWidget {
  const PathUnitSection({
    required this.pathUnit,
    required this.unitIndex,
    this.currentNodeKey,
    super.key,
  });

  final PathUnit pathUnit;
  final int unitIndex;

  /// Attached to the current node so the list can scroll to it.
  final GlobalKey? currentNodeKey;

  @override
  Widget build(BuildContext context) {
    final palette = pathUnit.unit.color.paletteOf(context.courseColors);
    final isEven = unitIndex.isEven;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = PathMetrics.scaleFor(constraints.maxWidth);
        return Column(
          children: [
            UnitHeaderCard(unit: pathUnit.unit, palette: palette),
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: PathMetrics.topPadding,
                    bottom: AppSpacing.xl,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        for (var i = 0; i < pathUnit.nodes.length; i++)
                          // Transform sits outside the padding: parents hit-test
                          // against their untransformed bounds, so a translated
                          // node inside a Padding would not receive taps.
                          Transform.translate(
                            offset: Offset(
                              PathMetrics.offsetFor(
                                unitIndex: unitIndex,
                                nodeIndex: i,
                                scale: scale,
                              ),
                              0,
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: i == pathUnit.nodes.length - 1
                                    ? 0
                                    : _gapAfter(pathUnit.nodes[i]),
                              ),
                              child: PathNodeEntry(
                                node: pathUnit.nodes[i],
                                palette: palette,
                                currentNodeKey: currentNodeKey,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: isEven ? PathMetrics.evenMascotLeft * scale : null,
                  right: isEven ? null : PathMetrics.oddMascotRight * scale,
                  top: isEven
                      ? PathMetrics.evenMascotTop
                      : PathMetrics.oddMascotTop,
                  child: IgnorePointer(
                    child: HopMascot(
                      width: PathMetrics.mascotWidth,
                      gaze: isEven ? HopGaze.right : HopGaze.left,
                      showCheeks: true,
                      decorative: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // Non-current nodes include their press depth in layout, so the gap shrinks
  // by that much to keep a face-to-face distance of PathMetrics.nodeGap.
  double _gapAfter(PathNode node) => node.state == NodeState.current
      ? PathMetrics.nodeGap
      : PathMetrics.nodeGap - AppDepth.node;
}
