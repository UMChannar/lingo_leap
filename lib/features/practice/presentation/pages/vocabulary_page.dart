import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/theme/app_radius.dart';
import 'package:lingo_leap/core/theme/app_spacing.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/utils/extensions/context_theme.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/vocabulary_cubit.dart';

class VocabularyPage extends StatelessWidget {
  const VocabularyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VocabularyCubit>(
      create: (_) => sl<VocabularyCubit>()..start(),
      child: const VocabularyScreen(),
    );
  }
}

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          tooltip: l10n.lessonClose,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(l10n.vocabularyTitle),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<VocabularyCubit, VocabularyState>(
          builder: (context, state) {
            return switch (state.status) {
              VocabularyStatus.initial || VocabularyStatus.loading =>
                LoadingView(semanticsLabel: l10n.commonLoading),
              VocabularyStatus.failure => ErrorView(
                title: l10n.practiceErrorTitle,
                message: state.failure?.message ?? '',
                onRetry: () => context.read<VocabularyCubit>().start(),
              ),
              VocabularyStatus.empty => EmptyView(
                icon: Icons.menu_book_outlined,
                title: l10n.vocabularyEmptyTitle,
                message: l10n.vocabularyEmptyMessage,
              ),
              VocabularyStatus.success => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.s,
                      AppSpacing.xl,
                      AppSpacing.m,
                    ),
                    child: TextField(
                      onChanged: context.read<VocabularyCubit>().updateQuery,
                      decoration: InputDecoration(
                        hintText: l10n.vocabularySearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: colors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          borderSide: BorderSide(
                            color: colors.outlineVariant,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          borderSide: BorderSide(
                            color: colors.outlineVariant,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: state.filteredWords.isEmpty
                        ? Center(
                            child: Text(
                              l10n.vocabularyNoMatches,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.xl,
                              0,
                              AppSpacing.xl,
                              AppSpacing.xl,
                            ),
                            itemCount: state.filteredWords.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.m),
                            itemBuilder: (context, index) => _VocabularyRow(
                              word: state.filteredWords[index],
                              onSpeak: () => context
                                  .read<VocabularyCubit>()
                                  .speak(state.filteredWords[index].target),
                            ),
                          ),
                  ),
                ],
              ),
            };
          },
        ),
      ),
    );
  }
}

class _VocabularyRow extends StatelessWidget {
  const _VocabularyRow({required this.word, required this.onSpeak});

  final LearnedWord word;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final game = context.gameColors;
    final percent = (word.strength * 100).round().clamp(0, 100);
    final barColor = word.strength >= 0.75
        ? colors.primary
        : word.strength >= 0.4
        ? game.streak
        : game.heart;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.outlineVariant, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(word.target, style: context.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  word.native,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                Semantics(
                  label: l10n.vocabularyStrengthLabel(percent),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: word.strength.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: colors.outlineVariant,
                      color: barColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          IconButton(
            onPressed: onSpeak,
            tooltip: l10n.guidebookPlayPhrase,
            icon: Icon(
              Icons.volume_up_rounded,
              color: context.lessonColors.selectionBorder,
            ),
          ),
        ],
      ),
    );
  }
}
