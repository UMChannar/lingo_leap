import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/flag_icon.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';
import 'package:lingo_leap/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:lingo_leap/features/profile/presentation/widgets/achievements_grid.dart';
import 'package:lingo_leap/features/profile/presentation/widgets/weekly_xp_chart.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (_) => sl<ProfileCubit>()..start(),
      child: const ProfileScreen(),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return switch (state.status) {
            ProfileStatus.initial || ProfileStatus.loading => LoadingView(
              semanticsLabel: l10n.profileLoadingLabel,
            ),
            ProfileStatus.failure => ErrorView(
              title: l10n.profileErrorTitle,
              message: state.failure?.message ?? '',
              onRetry: () => context.read<ProfileCubit>().start(),
            ),
            ProfileStatus.success => _ProfileContent(summary: state.summary!),
          };
        },
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.summary});

  final ProfileSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;
    final joinedLabel = DateFormat.yMMMM().format(summary.joinedAt.toLocal());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.primary, width: 2),
                ),
                child: const Center(
                  child: HopMascot(
                    width: 44,
                    gaze: HopGaze.center,
                    showCheeks: true,
                    decorative: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileGuestName,
                      style: context.textTheme.headlineSmall,
                    ),
                    Text(
                      l10n.profileJoined(joinedLabel),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const FlagIcon(language: CourseLanguage.spanish),
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                onPressed: () => context.pushNamed(Routes.settingsName),
                tooltip: l10n.settingsTitle,
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.profileStatsTitle, style: context.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.bolt_rounded,
                  color: game.streak,
                  value: '${summary.totalXp}',
                  label: l10n.profileStatTotalXp,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.local_fire_department_rounded,
                  color: game.streak,
                  value: '${summary.streakCurrent}',
                  label: l10n.profileStatStreak,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.emoji_events_rounded,
                  color: game.gem,
                  value: summary.leagueTier.label,
                  label: l10n.profileStatLeague,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.school_rounded,
                  color: colors.primary,
                  value:
                      '${summary.lessonsCompleted} / ${summary.wordsLearned}',
                  label:
                      '${l10n.profileStatLessons} · ${l10n.profileStatWords}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.profileWeeklyXpTitle, style: context.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.m),
          WeeklyXpChart(points: summary.last7DaysXp),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.profileAchievementsTitle,
            style: context.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.m),
          AchievementsGrid(achievements: summary.achievements),
        ],
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.outlineVariant, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium,
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
