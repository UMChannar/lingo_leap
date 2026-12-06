import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/key_phrase.dart';

class KeyPhraseList extends StatelessWidget {
  const KeyPhraseList({required this.phrases, this.onPlayPhrase, super.key});

  final List<KeyPhrase> phrases;
  final ValueChanged<String>? onPlayPhrase;

  static const double _horizontalPadding = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: colors.outlineVariant, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.tile - 2),
        child: Column(
          children: [
            for (var i = 0; i < phrases.length; i++) ...[
              if (i > 0)
                Divider(height: 2, thickness: 2, color: colors.outlineVariant),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _horizontalPadding,
                  vertical: AppSpacing.s,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              phrases[i].target,
                              style: textTheme.titleMedium?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            Text(
                              phrases[i].native,
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (onPlayPhrase != null)
                      IconButton(
                        onPressed: () => onPlayPhrase!(phrases[i].target),
                        tooltip: l10n.guidebookPlayPhrase,
                        icon: Icon(
                          Icons.volume_up_rounded,
                          color: context.lessonColors.selectionBorder,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
