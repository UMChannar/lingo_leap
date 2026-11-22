import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class ComingSoonTag extends StatelessWidget {
  const ComingSoonTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.comingSoon,
      textAlign: TextAlign.end,
      style: context.textTheme.labelMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
  }
}
