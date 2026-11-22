import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/two_column_row.dart';
import 'package:lingo_leap/features/course/domain/entities/grammar_tip.dart';
import 'package:lingo_leap/features/course/presentation/widgets/tip_body_text.dart';
import 'package:lingo_leap/features/course/presentation/widgets/tip_example_card.dart';

class GrammarTipCard extends StatelessWidget {
  const GrammarTipCard({required this.tip, super.key});

  final GrammarTip tip;

  static const double _iconSize = 20;
  static const int _columns = 2;

  @override
  Widget build(BuildContext context) {
    final course = context.courseColors;
    final examples = tip.examples;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: course.tipBackground,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: _iconSize,
                    color: course.tipTitle,
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: Text(
                      tip.title,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: course.tipTitle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              TipBodyText(body: tip.body),
              for (var i = 0; i < examples.length; i += _columns) ...[
                const SizedBox(height: AppSpacing.m),
                TwoColumnRow(
                  first: TipExampleCard(example: examples[i]),
                  second: i + 1 < examples.length
                      ? TipExampleCard(example: examples[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
