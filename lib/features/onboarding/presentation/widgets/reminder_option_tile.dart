import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/core/widgets/choice_card_palette.dart';

class ReminderOptionTile extends StatelessWidget {
  const ReminderOptionTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
    this.leadingIcon,
    super.key,
  });

  final String label;
  final String value;
  final IconData? leadingIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChoiceCardPalette.of(context, selected: selected);
    return AppChoiceCard(
      selected: selected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textTheme.bodyMedium?.copyWith(
              color: palette.secondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, color: palette.title),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  value,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: palette.title,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
