import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/core/widgets/choice_card_palette.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/option_icon_tile.dart';

class ReasonTile extends StatelessWidget {
  const ReasonTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChoiceCardPalette.of(context, selected: selected);
    return AppChoiceCard(
      selected: selected,
      radius: AppRadius.tile,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OptionIconTile(icon: icon, color: color),
          const SizedBox(height: AppSpacing.m),
          Text(
            label,
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium?.copyWith(
              color: palette.title,
            ),
          ),
        ],
      ),
    );
  }
}
