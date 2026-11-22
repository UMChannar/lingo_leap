import 'package:flutter/material.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

/// Renders tip text where `**word**` marks bold segments.
class TipBodyText extends StatelessWidget {
  const TipBodyText({required this.body, super.key});

  final String body;

  static const String _marker = '**';
  static const double _lineHeight = 1.5;

  @override
  Widget build(BuildContext context) {
    final base = context.textTheme.bodyMedium?.copyWith(
      color: context.courseColors.tipBody,
      height: _lineHeight,
    );
    final parts = body.split(_marker);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          for (var i = 0; i < parts.length; i++)
            TextSpan(
              text: parts[i],
              style: i.isOdd
                  ? const TextStyle(fontWeight: FontWeight.w800)
                  : null,
            ),
        ],
      ),
    );
  }
}
