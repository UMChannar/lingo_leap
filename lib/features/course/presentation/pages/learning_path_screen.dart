import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/constants/app_constants.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_bloc.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_event.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_state.dart';
import 'package:lingo_leap/features/course/presentation/widgets/learning_path_view.dart';
import 'package:lingo_leap/features/course/presentation/widgets/path_top_bar.dart';

class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: BlocBuilder<PathBloc, PathState>(
        builder: (context, state) {
          final course = state.course;
          return Column(
            children: [
              if (course != null)
                PathTopBar(
                  course: course,
                  streakDays: AppConstants.startingStreak,
                  gems: AppConstants.startingGems,
                  hearts: AppConstants.startingHearts,
                ),
              Expanded(
                child: switch (state.status) {
                  PathStatus.initial || PathStatus.loading => LoadingView(
                    semanticsLabel: l10n.pathLoadingLabel,
                  ),
                  PathStatus.failure => ErrorView(
                    title: l10n.pathErrorTitle,
                    message: state.failure?.message ?? '',
                    onRetry: () =>
                        context.read<PathBloc>().add(const PathRetried()),
                  ),
                  PathStatus.empty => EmptyView(
                    icon: Icons.map_outlined,
                    title: l10n.pathEmptyTitle,
                    message: l10n.pathEmptyMessage,
                    action: AppButton(
                      label: l10n.commonRetry,
                      onPressed: () =>
                          context.read<PathBloc>().add(const PathRetried()),
                    ),
                  ),
                  PathStatus.success => LearningPathView(path: state.path!),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
