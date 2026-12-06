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
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:lingo_leap/features/progress/presentation/widgets/gems_sheet.dart';
import 'package:lingo_leap/features/progress/presentation/widgets/hearts_sheet.dart';
import 'package:lingo_leap/features/progress/presentation/widgets/streak_sheet.dart';

class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progressCubit = context.watch<ProgressCubit?>();
    final userProgress = progressCubit?.state.progress;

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
                  streakDays:
                      userProgress?.streakCurrent ??
                      AppConstants.startingStreak,
                  gems: userProgress?.gems ?? AppConstants.startingGems,
                  hearts: userProgress?.hearts ?? AppConstants.startingHearts,
                  onStreakTap: progressCubit == null
                      ? null
                      : () => showStreakSheet(context, progressCubit),
                  onGemsTap: progressCubit == null
                      ? null
                      : () => showGemsSheet(context, progressCubit),
                  onHeartsTap: progressCubit == null
                      ? null
                      : () => showHeartsSheet(context, progressCubit),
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
