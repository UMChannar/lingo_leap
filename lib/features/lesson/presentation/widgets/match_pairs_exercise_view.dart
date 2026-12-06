import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/match_pair_tile.dart';

class MatchPairsExerciseView extends StatefulWidget {
  const MatchPairsExerciseView({
    required this.exercise,
    required this.answer,
    required this.enabled,
    required this.onTileTapped,
    required this.onMismatchCleared,
    super.key,
  });

  final MatchPairsExercise exercise;
  final MatchPairsAnswer answer;
  final bool enabled;
  final void Function({required bool isTarget, required String value})
  onTileTapped;
  final VoidCallback onMismatchCleared;

  @override
  State<MatchPairsExerciseView> createState() => _MatchPairsExerciseViewState();
}

class _MatchPairsExerciseViewState extends State<MatchPairsExerciseView> {
  static const Duration _mismatchDuration = Duration(milliseconds: 450);

  late List<String> _targets;
  late List<String> _natives;
  Timer? _mismatchTimer;

  @override
  void initState() {
    super.initState();
    _initColumns();
    _syncMismatchTimer();
  }

  @override
  void didUpdateWidget(MatchPairsExerciseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      _initColumns();
    }
    if (widget.answer.hasMismatch &&
        (oldWidget.answer.mismatchTarget != widget.answer.mismatchTarget ||
            oldWidget.answer.mismatchNative != widget.answer.mismatchNative)) {
      _syncMismatchTimer();
    } else if (!widget.answer.hasMismatch) {
      _mismatchTimer?.cancel();
      _mismatchTimer = null;
    }
  }

  void _initColumns() {
    final pairs = widget.exercise.pairs;
    _targets = [for (final pair in pairs) pair.target];
    _natives = [for (final pair in pairs) pair.native];
    if (_natives.length > 1) {
      final random = Random(widget.exercise.id.hashCode);
      _natives.shuffle(random);
      final allSameIndex = [
        for (var i = 0; i < pairs.length; i++) _natives[i] == pairs[i].native,
      ].every((same) => same);
      if (allSameIndex) {
        final first = _natives.removeAt(0);
        _natives.add(first);
      }
    }
  }

  void _syncMismatchTimer() {
    _mismatchTimer?.cancel();
    if (!widget.answer.hasMismatch) return;
    _mismatchTimer = Timer(_mismatchDuration, () {
      if (mounted) widget.onMismatchCleared();
    });
  }

  @override
  void dispose() {
    _mismatchTimer?.cancel();
    super.dispose();
  }

  bool _isNativeMatched(String native) {
    return widget.exercise.pairs.any(
      (pair) =>
          pair.native == native &&
          widget.answer.matchedTargets.contains(pair.target),
    );
  }

  MatchTileVisualState _targetState(String target) {
    if (widget.answer.matchedTargets.contains(target)) {
      return MatchTileVisualState.matched;
    }
    if (widget.answer.mismatchTarget == target) {
      return MatchTileVisualState.mismatch;
    }
    if (widget.answer.selectedTarget == target) {
      return MatchTileVisualState.selected;
    }
    return MatchTileVisualState.idle;
  }

  MatchTileVisualState _nativeState(String native) {
    if (_isNativeMatched(native)) {
      return MatchTileVisualState.matched;
    }
    if (widget.answer.mismatchNative == native) {
      return MatchTileVisualState.mismatch;
    }
    if (widget.answer.selectedNative == native) {
      return MatchTileVisualState.selected;
    }
    return MatchTileVisualState.idle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.lessonMatchPairsInstruction,
          style: context.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xl),
        for (var i = 0; i < _targets.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.m),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: MatchPairTile(
                    key: ValueKey('target_${_targets[i]}'),
                    label: _targets[i],
                    visualState: _targetState(_targets[i]),
                    onTap: widget.enabled
                        ? () => widget.onTileTapped(
                            isTarget: true,
                            value: _targets[i],
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: MatchPairTile(
                    key: ValueKey('native_${_natives[i]}'),
                    label: _natives[i],
                    visualState: _nativeState(_natives[i]),
                    onTap: widget.enabled
                        ? () => widget.onTileTapped(
                            isTarget: false,
                            value: _natives[i],
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
