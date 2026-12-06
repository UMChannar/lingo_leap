import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/core/widgets/app_button_variant.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/presentation/bloc/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (_) => sl<SettingsCubit>()..load(),
      child: const SettingsScreen(),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickReminderTime(
    BuildContext context,
    AppSettings settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );
    if (picked == null || !context.mounted) return;
    final minutes = picked.hour * 60 + picked.minute;
    await context.read<SettingsCubit>().setReminder(
      enabled: true,
      minutes: minutes,
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsResetTitle),
        content: Text(l10n.settingsResetMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.settingsResetCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.settingsResetConfirm),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      await context.read<SettingsCubit>().resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) =>
          (!previous.resetCompleted && current.resetCompleted) ||
          (previous.failure != current.failure && current.failure != null),
      listener: (context, state) {
        final message = state.resetCompleted
            ? l10n.settingsResetDone
            : state.failure?.message;
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            tooltip: l10n.lessonClose,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(l10n.settingsTitle),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              return switch (state.status) {
                SettingsStatus.initial || SettingsStatus.loading => LoadingView(
                  semanticsLabel: l10n.settingsLoadingLabel,
                ),
                SettingsStatus.failure => ErrorView(
                  title: l10n.settingsErrorTitle,
                  message: state.failure?.message ?? '',
                  onRetry: () => context.read<SettingsCubit>().load(),
                ),
                SettingsStatus.success => _SettingsBody(
                  settings: state.settings!,
                  onPickTime: () => _pickReminderTime(context, state.settings!),
                  onConfirmReset: () => _confirmReset(context),
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({
    required this.settings,
    required this.onPickTime,
    required this.onConfirmReset,
  });

  final AppSettings settings;
  final VoidCallback onPickTime;
  final VoidCallback onConfirmReset;

  String _formatTime(BuildContext context) {
    return TimeOfDay(
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
    ).format(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = context.read<SettingsCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsSectionLearning,
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.m),
          _SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsDailyGoal,
                  style: context.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.s),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    for (final goal in DailyGoal.values)
                      ChoiceChip(
                        label: Text('${goal.xpTarget} XP'),
                        selected: settings.dailyGoal == goal,
                        onSelected: (_) => cubit.setDailyGoal(goal),
                      ),
                  ],
                ),
                const Divider(height: AppSpacing.xl),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsDailyReminder),
                  value: settings.remindersEnabled,
                  onChanged: (enabled) => cubit.setReminder(
                    enabled: enabled,
                    minutes: settings.reminderMinutes,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsReminderTime),
                  trailing: Text(
                    _formatTime(context),
                    style: context.textTheme.titleSmall?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  onTap: onPickTime,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.settingsSectionPreferences,
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.m),
          _SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsSoundEffects),
                  value: settings.soundEffectsEnabled,
                  onChanged: cubit.setSoundEffects,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsSpeakingExercises),
                  value: settings.speakingExercisesEnabled,
                  onChanged: cubit.setSpeakingExercises,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsListeningExercises),
                  value: settings.listeningExercisesEnabled,
                  onChanged: cubit.setListeningExercises,
                ),
                const Divider(height: AppSpacing.xl),
                Text(l10n.settingsTheme, style: context.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.s),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.settingsThemeSystem),
                      selected:
                          settings.themePreference == AppThemePreference.system,
                      onSelected: (_) =>
                          cubit.setTheme(AppThemePreference.system),
                    ),
                    ChoiceChip(
                      label: Text(l10n.settingsThemeLight),
                      selected:
                          settings.themePreference == AppThemePreference.light,
                      onSelected: (_) =>
                          cubit.setTheme(AppThemePreference.light),
                    ),
                    ChoiceChip(
                      label: Text(l10n.settingsThemeDark),
                      selected:
                          settings.themePreference == AppThemePreference.dark,
                      onSelected: (_) =>
                          cubit.setTheme(AppThemePreference.dark),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.settingsSectionAccount,
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.m),
          _SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsGuestNotice,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                AppButton(
                  label: l10n.settingsResetProgress,
                  variant: AppButtonVariant.secondary,
                  onPressed: onConfirmReset,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: colors.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: const EdgeInsets.all(AppSpacing.l), child: child),
    );
  }
}
