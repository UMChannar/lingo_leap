import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_member.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
import 'package:lingo_leap/features/leagues/presentation/bloc/league_cubit.dart';

class LeaguesPage extends StatelessWidget {
  const LeaguesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LeagueCubit>(
      create: (_) => sl<LeagueCubit>()..start(),
      child: const LeaguesScreen(),
    );
  }
}

class LeaguesScreen extends StatelessWidget {
  const LeaguesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: BlocBuilder<LeagueCubit, LeagueState>(
        builder: (context, state) {
          return switch (state.status) {
            LeagueStatus.initial || LeagueStatus.loading => LoadingView(
              semanticsLabel: l10n.leaguesLoadingLabel,
            ),
            LeagueStatus.failure => ErrorView(
              title: l10n.leaguesErrorTitle,
              message: state.failure?.message ?? '',
              onRetry: () => context.read<LeagueCubit>().start(),
            ),
            LeagueStatus.success => _StandingsView(standings: state.standings!),
          };
        },
      ),
    );
  }
}

class _StandingsView extends StatelessWidget {
  const _StandingsView({required this.standings});

  final LeagueStandings standings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;
    final total = standings.members.length;
    final demotionStartIndex =
        total > LeagueRules.promotionCount + LeagueRules.demotionCount
        ? total - LeagueRules.demotionCount
        : -1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.m,
            AppSpacing.xl,
            AppSpacing.m,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: game.streak.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: game.streak,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.leaguesTierName(standings.tier.label),
                      style: context.textTheme.headlineSmall,
                    ),
                    Text(
                      l10n.leaguesRankSubtitle(standings.userRank),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(height: 2, thickness: 2, color: colors.outlineVariant),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.m,
              AppSpacing.l,
              AppSpacing.xl,
            ),
            itemCount: total,
            itemBuilder: (context, index) {
              final member = standings.members[index];
              final rank = index + 1;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (index == 0)
                    _ZoneBanner(
                      label: l10n.leaguesPromotionZone,
                      color: colors.primary,
                    ),
                  if (index == demotionStartIndex)
                    _ZoneBanner(
                      label: l10n.leaguesDemotionZone,
                      color: game.heart,
                    ),
                  _MemberRow(rank: rank, member: member),
                  const SizedBox(height: AppSpacing.s),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ZoneBanner extends StatelessWidget {
  const _ZoneBanner({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.s),
      child: Row(
        children: [
          Icon(Icons.trending_up_rounded, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: color,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.rank, required this.member});

  final int rank;
  final LeagueMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isMe = member.isCurrentUser;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.m,
      ),
      decoration: BoxDecoration(
        color: isMe ? colors.primaryContainer : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(
          color: isMe ? colors.primary : colors.outlineVariant,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall?.copyWith(
                color: isMe
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          CircleAvatar(
            radius: 18,
            backgroundColor: isMe
                ? colors.primary
                : colors.surfaceContainerHighest,
            child: Text(
              member.initials,
              style: context.textTheme.labelSmall?.copyWith(
                color: isMe ? colors.onPrimary : colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Text(
              isMe ? l10n.leaguesYouLabel : member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleSmall?.copyWith(
                color: isMe ? colors.onPrimaryContainer : colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Text(
            l10n.leaguesXpLabel(member.weeklyXp),
            style: context.textTheme.labelLarge?.copyWith(
              color: isMe ? colors.onPrimaryContainer : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
