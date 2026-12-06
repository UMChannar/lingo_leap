import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_hub_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/vocabulary_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/pages/practice_page.dart';
import 'package:lingo_leap/features/practice/presentation/pages/vocabulary_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockPracticeHubCubit extends MockCubit<PracticeHubState>
    implements PracticeHubCubit {}

class _MockVocabularyCubit extends MockCubit<VocabularyState>
    implements VocabularyCubit {}

void main() {
  testWidgets(
    'PracticeScreen renders all 3 cards in light and dark at 360dp / 1.3x',
    (tester) async {
      final cubit = _MockPracticeHubCubit();
      const state = PracticeHubState(
        status: PracticeHubStatus.success,
        overview: PracticeOverview(
          dueWordsCount: 4,
          totalWordsCount: 12,
          mistakesCount: 2,
        ),
      );
      whenListen(
        cubit,
        const Stream<PracticeHubState>.empty(),
        initialState: state,
      );

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpApp(
          const PracticeScreen(),
          providers: [BlocProvider<PracticeHubCubit>.value(value: cubit)],
          theme: theme,
          surfaceSize: const Size(360, 780),
          textScale: 1.3,
        );
        expect(find.text('Spaced repetition'), findsOneWidget);
        expect(find.text('Mistakes review'), findsOneWidget);
        expect(find.text('Vocabulary'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'VocabularyScreen renders words, strength bar and speaks on tap',
    (tester) async {
      final cubit = _MockVocabularyCubit();
      when(() => cubit.speak(any())).thenAnswer((_) async {});
      final word = LearnedWord(
        id: 'es_en_hola',
        courseId: 'es_en',
        target: 'Hola',
        native: 'Hello',
        strength: 0.75,
        ease: 2.5,
        intervalDays: 6,
        repetitions: 2,
        dueAt: DateTime.utc(2026, 3, 16),
      );
      whenListen(
        cubit,
        const Stream<VocabularyState>.empty(),
        initialState: VocabularyState(
          status: VocabularyStatus.success,
          words: [word],
        ),
      );

      await tester.pumpApp(
        const VocabularyScreen(),
        providers: [BlocProvider<VocabularyCubit>.value(value: cubit)],
        surfaceSize: const Size(360, 780),
        textScale: 1.3,
      );

      expect(find.text('Hola'), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
      await tester.tap(find.byTooltip('Play pronunciation'));
      verify(() => cubit.speak('Hola')).called(1);
      expect(tester.takeException(), isNull);
    },
  );
}
