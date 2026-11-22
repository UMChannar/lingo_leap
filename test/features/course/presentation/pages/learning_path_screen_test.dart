import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/core/widgets/error_view.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/course/domain/services/path_state_calculator.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_bloc.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_event.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_state.dart';
import 'package:lingo_leap/features/course/presentation/pages/learning_path_screen.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../course_fixtures.dart';

class _MockPathBloc extends MockBloc<PathEvent, PathState>
    implements PathBloc {}

void main() {
  late _MockPathBloc bloc;

  final path = const PathStateCalculator().build(
    buildOutline(
      unitCount: 3,
      lessonsPerUnit: 5,
      progress: {'es_en.u1.l1': done('es_en.u1.l1')},
    ),
  );
  final successState = PathState(
    status: PathStatus.success,
    course: CourseLanguage.spanish,
    path: path,
  );

  setUpAll(() => registerFallbackValue(const PathRetried()));

  setUp(() => bloc = _MockPathBloc());

  void stubState(PathState state) =>
      whenListen(bloc, const Stream<PathState>.empty(), initialState: state);

  Future<void> pump(
    WidgetTester tester,
    PathState state, {
    Size size = const Size(400, 900),
    double textScale = 1,
    ThemeData? theme,
  }) {
    stubState(state);
    return tester.pumpApp(
      BlocProvider<PathBloc>.value(
        value: bloc,
        child: const Scaffold(body: LearningPathScreen()),
      ),
      surfaceSize: size,
      textScale: textScale,
      theme: theme,
    );
  }

  testWidgets('loading shows the skeleton', (tester) async {
    await pump(tester, const PathState(status: PathStatus.loading));
    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('failure shows the message and retry adds PathRetried', (
    tester,
  ) async {
    await pump(
      tester,
      const PathState(
        status: PathStatus.failure,
        failure: CacheFailure('Please try again.'),
      ),
    );
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('We couldn\'t load your path'), findsOneWidget);
    expect(find.text('Please try again.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const PathRetried())).called(1);
  });

  testWidgets('empty shows the empty view with a retry action', (tester) async {
    await pump(tester, const PathState(status: PathStatus.empty));
    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('No lessons yet'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const PathRetried())).called(1);
  });

  testWidgets('success shows the top bar, units, nodes and START', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, successState);

    expect(find.text('ES'), findsOneWidget);
    expect(find.bySemanticsLabel('Course: Spanish'), findsOneWidget);
    expect(find.bySemanticsLabel('Streak 0 days'), findsOneWidget);
    expect(find.bySemanticsLabel('0 gems'), findsOneWidget);
    expect(find.bySemanticsLabel('5 hearts'), findsOneWidget);

    for (final n in [1, 2, 3]) {
      expect(find.text('UNIT $n · SECTION 1'), findsOneWidget);
    }
    expect(find.text('Unit title 1'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);
    expect(find.bySemanticsLabel('Lesson 1, completed'), findsOneWidget);
    expect(find.bySemanticsLabel('Lesson 2, start'), findsOneWidget);
    expect(find.bySemanticsLabel('Lesson 3, locked'), findsWidgets);
    expect(find.bySemanticsLabel('Unit checkpoint, locked'), findsWidgets);
    expect(find.bySemanticsLabel('Open guidebook'), findsNWidgets(3));
    handle.dispose();
  });

  testWidgets('a started current lesson shows JUMP BACK IN', (tester) async {
    final startedPath = const PathStateCalculator().build(
      buildOutline(progress: {'es_en.u1.l1': started('es_en.u1.l1')}),
    );
    await pump(
      tester,
      PathState(
        status: PathStatus.success,
        course: CourseLanguage.spanish,
        path: startedPath,
      ),
    );
    expect(find.text('JUMP BACK IN'), findsOneWidget);
    expect(find.text('START'), findsNothing);
  });

  testWidgets('tapping a locked node explains why it is locked', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, successState);

    final locked = find.bySemanticsLabel('Lesson 3, locked').first;
    await tester.ensureVisible(locked);
    await tester.pump();
    await tester.tap(locked);
    await tester.pump();

    expect(
      find.text('Complete the lessons above to unlock this one.'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tapping a locked checkpoint explains the rule', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, successState);

    final checkpoint = find.bySemanticsLabel('Unit checkpoint, locked').first;
    await tester.ensureVisible(checkpoint);
    await tester.pump();
    await tester.tap(checkpoint);
    await tester.pump();

    expect(
      find.text('Finish every lesson in this unit to unlock the checkpoint.'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tapping the current node opens its lesson route', (
    tester,
  ) async {
    stubState(successState);
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });

    final router = GoRouter(
      initialLocation: Routes.learn,
      routes: [
        GoRoute(
          path: Routes.learn,
          builder: (context, state) => BlocProvider<PathBloc>.value(
            value: bloc,
            child: const Scaffold(body: LearningPathScreen()),
          ),
          routes: [
            GoRoute(
              path: Routes.lessonSegment,
              name: Routes.lessonName,
              builder: (context, state) =>
                  Text('opened ${state.pathParameters[Routes.lessonIdParam]}'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Lesson 2, start'));
    await tester.pumpAndSettle();
    expect(find.text('opened es_en.u1.l2'), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/learn/lesson/es_en.u1.l2',
    );
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('360dp wide at text scale 1.3 has no overflow ($name)', (
      tester,
    ) async {
      await pump(
        tester,
        successState,
        size: const Size(360, 800),
        textScale: 1.3,
        theme: theme,
      );
      expect(tester.takeException(), isNull);

      // Scroll through every unit to lay them all out.
      final scrollable = find.byType(Scrollable).first;
      for (var i = 0; i < 6; i++) {
        await tester.drag(scrollable, const Offset(0, -600));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
