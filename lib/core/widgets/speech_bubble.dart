import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/theme/app_text.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

class SpeechBubble extends StatelessWidget {
  const SpeechBubble({required this.text, super.key});

  final String text;

  static const double _bigRadius = 20;
  static const double _tailRadius = 6;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant, width: 2),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(_bigRadius),
          topRight: Radius.circular(_bigRadius),
          bottomRight: Radius.circular(_bigRadius),
          bottomLeft: Radius.circular(_tailRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.m,
        ),
        child: Text(
          text,
          style: context.textTheme.titleLarge?.copyWith(
            fontFamily: AppText.heading,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
