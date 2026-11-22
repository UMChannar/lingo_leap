import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/app_nav_item.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({
    required this.currentIndex,
    required this.onSelected,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final bottom = math.max(
      AppSpacing.xl,
      MediaQuery.viewPaddingOf(context).bottom,
    );
    final items = [
      (Icons.home_outlined, l10n.tabLearn),
      (Icons.fitness_center_rounded, l10n.tabPractice),
      (Icons.emoji_events_outlined, l10n.tabLeagues),
      (Icons.person_outline_rounded, l10n.tabProfile),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant, width: 2)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.m,
          bottom,
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: AppNavItem(
                  icon: items[i].$1,
                  label: items[i].$2,
                  selected: i == currentIndex,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
