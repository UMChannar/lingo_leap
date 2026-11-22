import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_choice_card.dart';
import 'package:lingo_leap/core/widgets/app_radio_indicator.dart';
import 'package:lingo_leap/core/widgets/choice_card_palette.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/coming_soon_tag.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/option_icon_tile.dart';

class LevelOptionCard extends StatelessWidget {
  const LevelOptionCard({
    required this.icon,
    required this.color,
    required this.shadowColor,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color shadowColor;
  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  static const double _tileSize = 60;

  @override
  Widget build(BuildContext context) {
    final palette = ChoiceCardPalette.of(
      context,
      selected: selected,
      enabled: enabled,
    );
    return AppChoiceCard(
      selected: selected,
      enabled: enabled,
      radius: AppRadius.tile,
      onTap: onTap,
      child: Row(
        children: [
          OptionIconTile(
            icon: icon,
            color: enabled ? color : context.colors.outline,
            shadowColor: enabled ? shadowColor : null,
            size: _tileSize,
          ),
          const SizedBox(width: AppSpacing.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: palette.title,
                  ),
                ),
                Text(
                  subtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: palette.secondary,
                  ),
                ),
                if (!enabled) const ComingSoonTag(),
              ],
            ),
          ),
          if (enabled) ...[
            const SizedBox(width: AppSpacing.m),
            AppRadioIndicator(selected: selected),
          ],
        ],
      ),
    );
  }
}
