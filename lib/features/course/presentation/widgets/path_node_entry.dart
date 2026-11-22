import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/unit_palette.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/course/domain/entities/node_state.dart';
import 'package:lingo_leap/features/course/domain/entities/path_node.dart';
import 'package:lingo_leap/features/course/presentation/widgets/current_node_group.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_node_button.dart';

/// One node on the path: opens the lesson, or explains why it is locked.
class PathNodeEntry extends StatelessWidget {
  const PathNodeEntry({
    required this.node,
    required this.palette,
    this.currentNodeKey,
    super.key,
  });

  final PathNode node;
  final UnitPalette palette;
  final GlobalKey? currentNodeKey;

  @override
  Widget build(BuildContext context) {
    final onPressed = node.state == NodeState.locked
        ? () => _showLockedMessage(context)
        : () => context.pushNamed(
            Routes.lessonName,
            pathParameters: {Routes.lessonIdParam: node.lesson.id},
          );
    if (node.state == NodeState.current) {
      return CurrentNodeGroup(
        key: currentNodeKey,
        node: node,
        palette: palette,
        onPressed: onPressed,
      );
    }
    return PathNodeButton(node: node, palette: palette, onPressed: onPressed);
  }

  void _showLockedMessage(BuildContext context) {
    final l10n = context.l10n;
    final message = node.lesson.kind == LessonKind.checkpoint
        ? l10n.pathLockedCheckpointMessage
        : l10n.pathLockedLessonMessage;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
