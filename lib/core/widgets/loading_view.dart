import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';

/// Static skeleton (no shimmer) shown while a screen loads.
class LoadingView extends StatelessWidget {
  const LoadingView({required this.semanticsLabel, super.key});

  final String semanticsLabel;

  static const double _cardHeight = 88;
  static const double _nodeWidth = 70;
  static const double _nodeHeight = 64;
  static const int _nodeCount = 5;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.surfaceContainer;
    return Semantics(
      label: semanticsLabel,
      container: true,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                ),
                child: const SizedBox(
                  height: _cardHeight,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              for (var i = 0; i < _nodeCount; i++) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: const SizedBox(width: _nodeWidth, height: _nodeHeight),
                ),
                const SizedBox(height: AppSpacing.l),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
