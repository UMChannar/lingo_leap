import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/two_column_row.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/onboarding_labels.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/reminder_option_tile.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/reminder_preview_card.dart';

class ReminderStep extends StatelessWidget {
  const ReminderStep({
    required this.time,
    required this.course,
    required this.goal,
    required this.onPreset,
    required this.onCustom,
    super.key,
  });

  final ReminderTime time;
  final CourseLanguage course;
  final DailyGoal goal;
  final ValueChanged<ReminderTime> onPreset;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isCustom = !time.isPreset;

    final presets = {
      ReminderTime.morning: l10n.reminderMorning,
      ReminderTime.lunch: l10n.reminderLunch,
      ReminderTime.evening: l10n.reminderEvening,
    };
    final tiles = [
      for (final MapEntry(key: value, value: label) in presets.entries)
        ReminderOptionTile(
          label: label,
          value: value.formatted(context),
          selected: time == value,
          onTap: () => onPreset(value),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.reminderTitle, style: context.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.s),
        Text(
          l10n.reminderSubtitle,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        TwoColumnRow(first: tiles[0], second: tiles[1]),
        const SizedBox(height: AppSpacing.m),
        TwoColumnRow(
          first: tiles[2],
          second: ReminderOptionTile(
            label: l10n.reminderCustom,
            value: isCustom ? time.formatted(context) : l10n.reminderPick,
            leadingIcon: isCustom ? null : Icons.schedule,
            selected: isCustom,
            onTap: onCustom,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ReminderPreviewCard(
          timeText: time.formatted(context),
          minutes: goal.minutes,
          language: course.label(l10n),
        ),
      ],
    );
  }
}
