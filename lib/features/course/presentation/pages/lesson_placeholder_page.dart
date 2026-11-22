import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';

/// Stands in for the lesson player until Milestone 3 replaces it.
class LessonPlaceholderPage extends StatelessWidget {
  const LessonPlaceholderPage({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: () => context.pop(),
                tooltip: l10n.lessonPlaceholderClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            Expanded(
              child: EmptyView(
                icon: Icons.school_outlined,
                title: l10n.lessonPlaceholderTitle,
                message: l10n.lessonPlaceholderMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
