import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_motion.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_unit_section.dart';

class LearningPathView extends StatefulWidget {
  const LearningPathView({required this.path, super.key});

  final LearningPath path;

  static const double _scrollAlignment = 0.3;

  @override
  State<LearningPathView> createState() => _LearningPathViewState();
}

class _LearningPathViewState extends State<LearningPathView> {
  final GlobalKey _currentNodeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  void _scrollToCurrent() {
    final target = _currentNodeKey.currentContext;
    if (!mounted || target == null) return;
    Scrollable.ensureVisible(
      target,
      alignment: LearningPathView._scrollAlignment,
      duration: AppMotion.transition,
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.path;
    return SingleChildScrollView(
      child: Column(
        children: [
          for (var i = 0; i < path.units.length; i++)
            PathUnitSection(
              pathUnit: path.units[i],
              unitIndex: i,
              currentNodeKey: _currentNodeKey,
            ),
        ],
      ),
    );
  }
}
