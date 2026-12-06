import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/domain/services/lesson_queue.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_phase.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_state.dart';
import 'package:lingo_leap/features/lesson/presentation/pages/lesson_screen.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_xp_breakdown.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../lesson_fixtures.dart';

class _MockLessonBloc extends MockBloc<LessonEvent, LessonState>
    implements LessonBloc {}

void main() {
  late LessonBloc bloc;

  setUp(() {
    bloc = _MockLessonBloc();
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    LessonState state, {
    ThemeData? theme,
    Size surfaceSize = const Size(400, 900),
    double textScale = 1.0,
  }) async {
    whenListen(bloc, const Stream<LessonState>.empty(), initialState: state);
    await tester.pumpApp(
      const LessonScreen(),
      providers: [BlocProvider<LessonBloc>.value(value: bloc)],
      theme: theme,
      surfaceSize: surfaceSize,
      textScale: textScale,
    );
  }

  testWidgets('renders LoadingView while loading', (tester) async {
    await pumpScreen(tester, const LessonState(phase: LessonPhase.loading));
    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('renders ErrorView and retries on button tap', (tester) async {
    await pumpScreen(
      tester,
      const LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.failure,
        failure: CacheFailure('Could not read lesson'),
      ),
    );
    expect(find.text("We couldn't load this lesson"), findsOneWidget);
    expect(find.text('Could not read lesson'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const LessonRetried())).called(1);
  });

  testWidgets('renders EmptyView when lesson has no exercises', (tester) async {
    await pumpScreen(tester, const LessonState(phase: LessonPhase.empty));
    expect(find.text('No exercises available'), findsOneWidget);
    expect(find.text('BACK TO PATH'), findsOneWidget);
  });

  testWidgets('renders MCQ exercise, dispatches option tap and Check', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([mcqExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [mcqExercise]),
        queue: queue,
        answer: const SingleChoiceAnswer('la mujer'),
      ),
    );

    expect(find.text('Which one is “the woman”?'), findsOneWidget);
    expect(find.text('la mujer'), findsOneWidget);
    expect(find.text('el hombre'), findsOneWidget);

    await tester.tap(find.text('la niña'));
    verify(() => bloc.add(const McqOptionSelected('la niña'))).called(1);

    await tester.tap(find.text('CHECK'));
    verify(() => bloc.add(const AnswerSubmitted())).called(1);
  });

  testWidgets('renders WordBank exercise and dispatches tile taps', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([wordBankExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [wordBankExercise]),
        queue: queue,
        answer: const WordBankAnswer([1]),
      ),
    );

    expect(find.text('Good morning, Ana.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bank_4')));
    verify(() => bloc.add(const WordBankTileTapped(4))).called(1);

    await tester.tap(find.byKey(const ValueKey('answer_1')));
    verify(() => bloc.add(const WordBankSelectedRemoved(0))).called(1);
  });

  testWidgets('renders MatchPairs exercise without Check button', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([matchPairsExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [matchPairsExercise]),
        queue: queue,
        answer: const MatchPairsAnswer(),
      ),
    );

    expect(find.text('Tap the matching pairs'), findsOneWidget);
    expect(find.text('CHECK'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('target_Hola')));
    verify(() => bloc.add(const MatchTileTapped(isTarget: true, value: 'Hola')))
        .called(1);
  });

  testWidgets(
    'renders wrong feedback sheet with expected answer and Continue',
    (tester) async {
      final queue = LessonQueue.fromExercises([mcqExercise]);
      await pumpScreen(
        tester,
        LessonState(
          lessonId: 'es_en.u1.l1',
          phase: LessonPhase.feedback,
          content: sampleLessonContent(exercises: [mcqExercise]),
          queue: queue,
          hearts: 4,
          lastResult: const AnswerResult(
            correct: false,
            typo: false,
            expected: 'la mujer',
          ),
        ),
      );

      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('Correct answer:'), findsOneWidget);
      expect(find.text('CONTINUE'), findsOneWidget);

      await tester.tap(find.text('CONTINUE'));
      verify(() => bloc.add(const ContinuePressed())).called(1);
    },
  );

  testWidgets('opens quit confirmation sheet when close button is tapped', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([mcqExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [mcqExercise]),
        queue: queue,
      ),
    );

    await tester.tap(find.byTooltip('Close lesson'));
    await tester.pumpAndSettle();

    expect(find.text('Wait, don’t go!'), findsOneWidget);
    expect(find.text('KEEP LEARNING'), findsOneWidget);
    expect(find.text('END SESSION'), findsOneWidget);

    await tester.tap(find.text('KEEP LEARNING'));
    await tester.pumpAndSettle();
    expect(find.text('Wait, don’t go!'), findsNothing);
  });

  testWidgets(
    'renders LessonCompleteView with guest save prompt on first lesson, light and dark at 360dp',
    (tester) async {
      final state = LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.completed,
        content: sampleLessonContent(exercises: [mcqExercise]),
        queue: LessonQueue.fromExercises([mcqExercise]).markCorrect(),
        elapsed: const Duration(seconds: 75),
        isFirstCompletedLesson: true,
        reward: const LessonRewardResult(
          xpBreakdown: LessonXpBreakdown(
            exerciseXp: 20,
            completionBonus: 10,
            perfectBonus: 5,
            comboBonus: 5,
            gemsEarned: 10,
          ),
          dailyGoalMetNow: true,
          streakAfter: 1,
          todayXpAfter: 40,
          dailyGoalXp: 20,
        ),
      );

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await pumpScreen(
          tester,
          state,
          theme: theme,
          surfaceSize: const Size(360, 780),
          textScale: 1.3,
        );
        expect(find.text('Lesson complete!'), findsOneWidget);
        expect(find.text('+40'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('1:15'), findsOneWidget);
        expect(find.text('+5 combo'), findsOneWidget);
        expect(find.text('+5 perfect'), findsOneWidget);
        expect(find.text('+10 gems'), findsOneWidget);
        expect(find.text('Daily goal met!'), findsOneWidget);
        expect(find.text('Save your progress'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('renders OutOfHeartsView and restarts on Try again', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.outOfHearts,
        content: sampleLessonContent(exercises: [mcqExercise]),
        hearts: 0,
      ),
      surfaceSize: const Size(360, 780),
      textScale: 1.3,
    );

    expect(find.text('You ran out of hearts!'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    verify(() => bloc.add(const LessonRestarted())).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders TypeTranslate exercise, accent helper chips and dispatches text',
    (tester) async {
      final queue = LessonQueue.fromExercises([typeTranslateExercise]);
      await pumpScreen(
        tester,
        LessonState(
          lessonId: 'es_en.u1.l1',
          phase: LessonPhase.answering,
          content: sampleLessonContent(exercises: [typeTranslateExercise]),
          queue: queue,
          answer: const TextInputAnswer(''),
        ),
        surfaceSize: const Size(360, 780),
        textScale: 1.3,
      );

      expect(find.text('Type the Spanish translation'), findsOneWidget);
      expect(find.text('Hi, how are you?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Hola');
      verify(() => bloc.add(const TextAnswerChanged('Hola'))).called(1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders FillBlank exercise and dispatches option tap', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([fillBlankExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [fillBlankExercise]),
        queue: queue,
        answer: const SingleChoiceAnswer('Buenos'),
      ),
      theme: AppTheme.dark,
      surfaceSize: const Size(360, 780),
      textScale: 1.3,
    );

    expect(find.text('Fill in the blank'), findsOneWidget);
    expect(find.text('Good morning!'), findsOneWidget);
    await tester.tap(find.text('Buenas'));
    verify(() => bloc.add(const FillBlankOptionSelected('Buenas'))).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders ListenTap exercise and dispatches audio + tile taps', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([listenTapExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [listenTapExercise]),
        queue: queue,
        answer: const WordBankAnswer([]),
      ),
      surfaceSize: const Size(360, 780),
      textScale: 1.3,
    );

    expect(find.text('Tap what you hear'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Play audio'));
    verify(() => bloc.add(const AudioRequested())).called(1);

    await tester.tap(find.bySemanticsLabel('Play slowly'));
    verify(() => bloc.add(const AudioRequested(slow: true))).called(1);

    await tester.tap(find.byKey(const ValueKey('listen_bank_0')));
    verify(() => bloc.add(const WordBankTileTapped(0))).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders ListenType exercise in dark mode without overflow', (
    tester,
  ) async {
    final queue = LessonQueue.fromExercises([listenTypeExercise]);
    await pumpScreen(
      tester,
      LessonState(
        lessonId: 'es_en.u1.l1',
        phase: LessonPhase.answering,
        content: sampleLessonContent(exercises: [listenTypeExercise]),
        queue: queue,
        answer: const TextInputAnswer('Muchas'),
      ),
      theme: AppTheme.dark,
      surfaceSize: const Size(360, 780),
      textScale: 1.3,
    );

    expect(find.text('Type what you hear'), findsOneWidget);
    await tester.tap(find.text('CHECK'));
    verify(() => bloc.add(const AnswerSubmitted())).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders Speak exercise, mic button, transcript and skip action',
    (tester) async {
      final queue = LessonQueue.fromExercises([speakExercise]);
      await pumpScreen(
        tester,
        LessonState(
          lessonId: 'es_en.u1.l1',
          phase: LessonPhase.answering,
          content: sampleLessonContent(exercises: [speakExercise]),
          queue: queue,
          answer: const TextInputAnswer('Buenos días'),
        ),
        surfaceSize: const Size(360, 780),
        textScale: 1.3,
      );

      expect(find.text('Speak this sentence'), findsOneWidget);
      expect(find.text('Buenos días.'), findsOneWidget);
      expect(find.text('You said:'), findsOneWidget);

      await tester.tap(find.text('TAP TO SPEAK'));
      verify(() => bloc.add(const SpeakListenToggled())).called(1);

      await tester.tap(find.text("CAN'T SPEAK NOW"));
      verify(() => bloc.add(const SpeakSkipped())).called(1);
      expect(tester.takeException(), isNull);
    },
  );
}
