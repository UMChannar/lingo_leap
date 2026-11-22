import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_depth.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_pressable.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/course/domain/entities/node_state.dart';
import 'package:lingo_leap/features/course/domain/entities/path_node.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_metrics.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';

class PathNodeButton extends StatelessWidget {
  const PathNodeButton({
    required this.node,
    required this.palette,
    this.onPressed,
    super.key,
  });

  final PathNode node;
  final UnitPalette palette;
  final VoidCallback? onPressed;

  bool get _isCheckpoint => node.lesson.kind == LessonKind.checkpoint;

  @override
  Widget build(BuildContext context) {
    final course = context.courseColors;
    final locked = node.state == NodeState.locked;
    final (width, height, radius) = _isCheckpoint
        ? (
            PathMetrics.checkpointWidth,
            PathMetrics.checkpointHeight,
            PathMetrics.checkpointRadius,
          )
        : node.state == NodeState.current
        ? (
            PathMetrics.currentWidth,
            PathMetrics.currentHeight,
            PathMetrics.currentRadius,
          )
        : (
            PathMetrics.nodeWidth,
            PathMetrics.nodeHeight,
            PathMetrics.nodeRadius,
          );
    final (icon, iconSize) = _isCheckpoint
        ? (Icons.emoji_events_outlined, PathMetrics.trophyIconSize)
        : switch (node.state) {
            NodeState.completed => (
              Icons.check_rounded,
              PathMetrics.checkIconSize,
            ),
            NodeState.current => (Icons.star_rounded, PathMetrics.starIconSize),
            NodeState.locked => (
              Icons.lock_outline_rounded,
              PathMetrics.lockIconSize,
            ),
          };
    return AppPressable(
      color: locked ? course.lockedFill : palette.fill,
      shadowColor: locked ? course.lockedShadow : palette.shadow,
      depth: AppDepth.node,
      radius: radius,
      onPressed: onPressed,
      semanticLabel: _label(context.l10n),
      child: SizedBox(
        width: width,
        height: height,
        child: Icon(
          icon,
          size: iconSize,
          color: locked ? course.lockedIcon : context.gameColors.onAccent,
        ),
      ),
    );
  }

  String _label(AppLocalizations l10n) {
    final number = node.lesson.position + 1;
    return switch ((_isCheckpoint, node.state)) {
      (false, NodeState.completed) => l10n.pathLessonCompleted(number),
      (false, NodeState.current) =>
        node.isStarted
            ? l10n.pathLessonContinue(number)
            : l10n.pathLessonStart(number),
      (false, NodeState.locked) => l10n.pathLessonLocked(number),
      (true, NodeState.completed) => l10n.pathCheckpointCompleted,
      (true, NodeState.current) =>
        node.isStarted ? l10n.pathCheckpointContinue : l10n.pathCheckpointStart,
      (true, NodeState.locked) => l10n.pathCheckpointLocked,
    };
  }
}
