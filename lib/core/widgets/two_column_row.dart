import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';

class TwoColumnRow extends StatelessWidget {
  const TwoColumnRow({required this.first, required this.second, super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          const SizedBox(width: AppSpacing.m),
          Expanded(child: second),
        ],
      ),
    );
  }
}
