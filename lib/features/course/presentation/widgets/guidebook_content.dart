import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:lingo_leap/features/course/presentation/widgets/grammar_tip_card.dart';
import 'package:lingo_leap/features/course/presentation/widgets/guidebook_header.dart';
import 'package:lingo_leap/features/course/presentation/widgets/key_phrase_list.dart';

class GuidebookContent extends StatelessWidget {
  const GuidebookContent({
    required this.guidebook,
    this.onPlayPhrase,
    super.key,
  });

  final UnitGuidebook guidebook;
  final ValueChanged<String>? onPlayPhrase;

  static const double _verticalPadding = 20;
  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headingStyle = context.textTheme.titleLarge;
    const headingPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xs);
    return SingleChildScrollView(
      child: Column(
        children: [
          GuidebookHeader(guidebook: guidebook),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l,
              vertical: _verticalPadding,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: headingPadding,
                    child: Text(l10n.guidebookKeyPhrases, style: headingStyle),
                  ),
                  const SizedBox(height: _gap),
                  KeyPhraseList(
                    phrases: guidebook.keyPhrases,
                    onPlayPhrase: onPlayPhrase,
                  ),
                  const SizedBox(height: _gap),
                  Padding(
                    padding: headingPadding,
                    child: Text(l10n.guidebookGrammarTip, style: headingStyle),
                  ),
                  for (final tip in guidebook.tips) ...[
                    const SizedBox(height: _gap),
                    GrammarTipCard(tip: tip),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
