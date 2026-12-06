import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/features/course/domain/entities/grammar_tip.dart';
import 'package:lingo_leap/features/course/domain/entities/key_phrase.dart';
import 'package:lingo_leap/features/course/domain/entities/tip_example.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_cubit.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_state.dart';
import 'package:lingo_leap/features/course/presentation/pages/guidebook_page.dart';
import 'package:lingo_leap/features/course/presentation/widgets/tip_body_text.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockGuidebookCubit extends MockCubit<GuidebookState>
    implements GuidebookCubit {}

void main() {
  const guidebook = UnitGuidebook(
    unitId: 'es_en.u1',
    unitNumber: 1,
    unitTitle: 'Greetings & basics',
    unitDescription: 'Say hello, introduce yourself and be polite.',
    color: UnitColor.leap,
    keyPhrases: [
      KeyPhrase(target: 'Hola, ¿qué tal?', native: 'Hi, how’s it going?'),
      KeyPhrase(target: 'Me llamo Ana.', native: 'My name is Ana.'),
      KeyPhrase(target: 'Mucho gusto.', native: 'Nice to meet you.'),
    ],
    tips: [
      GrammarTip(
        title: 'Two ways to say “you”',
        body:
            'Use **tú** with friends and family. '
            'Use **usted** with strangers, elders and at work.',
        examples: [
          TipExample(target: '¿Cómo estás?', label: 'informal'),
          TipExample(target: '¿Cómo está?', label: 'formal'),
        ],
      ),
    ],
  );

  late _MockGuidebookCubit cubit;

  setUp(() {
    cubit = _MockGuidebookCubit();
    when(() => cubit.load(any())).thenAnswer((_) async {});
    when(() => cubit.speakPhrase(any())).thenAnswer((_) async {});
    sl.registerFactory<GuidebookCubit>(() => cubit);
  });

  tearDown(sl.reset);

  void stubState(GuidebookState state) => whenListen(
    cubit,
    const Stream<GuidebookState>.empty(),
    initialState: state,
  );

  testWidgets('success renders the unit, phrases and the bold tip', (
    tester,
  ) async {
    stubState(
      const GuidebookState(
        status: GuidebookStatus.success,
        guidebook: guidebook,
      ),
    );
    await tester.pumpApp(const GuidebookPage(unitId: 'es_en.u1'));

    expect(find.text('UNIT 1 GUIDEBOOK'), findsOneWidget);
    expect(find.text('Greetings & basics'), findsOneWidget);
    expect(
      find.text('Say hello, introduce yourself and be polite.'),
      findsOneWidget,
    );
    expect(find.text('Key phrases'), findsOneWidget);
    expect(find.text('Hola, ¿qué tal?'), findsOneWidget);
    expect(find.text('Hi, how’s it going?'), findsOneWidget);
    expect(find.text('Me llamo Ana.'), findsOneWidget);
    expect(find.text('Nice to meet you.'), findsOneWidget);
    expect(find.text('Grammar tip'), findsOneWidget);
    expect(find.text('Two ways to say “you”'), findsOneWidget);
    expect(find.text('informal'), findsOneWidget);
    expect(find.text('¿Cómo está?'), findsOneWidget);
    expect(find.byTooltip('Close guidebook'), findsOneWidget);

    final body = tester.widget<RichText>(
      find.descendant(
        of: find.byType(TipBodyText),
        matching: find.byType(RichText),
      ),
    );
    final plain = body.text.toPlainText();
    expect(plain, startsWith('Use tú with friends'));
    expect(plain, isNot(contains('*')));
    final bold = <String>[];
    body.text.visitChildren((span) {
      if (span is TextSpan && span.style?.fontWeight == FontWeight.w800) {
        bold.add(span.text!);
      }
      return true;
    });
    expect(bold, ['tú', 'usted']);

    final speakerButtons = find.byTooltip('Play pronunciation');
    expect(speakerButtons, findsNWidgets(3));
    await tester.tap(speakerButtons.first);
    verify(() => cubit.speakPhrase('Hola, ¿qué tal?')).called(1);
  });

  testWidgets('success renders in dark mode without errors', (tester) async {
    stubState(
      const GuidebookState(
        status: GuidebookStatus.success,
        guidebook: guidebook,
      ),
    );
    await tester.pumpApp(
      const GuidebookPage(unitId: 'es_en.u1'),
      surfaceSize: const Size(360, 800),
      textScale: 1.3,
      theme: AppTheme.dark,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Greetings & basics'), findsOneWidget);
  });

  testWidgets('failure shows a retry and a close button', (tester) async {
    stubState(
      const GuidebookState(
        status: GuidebookStatus.failure,
        failure: CacheFailure('Please try again.'),
      ),
    );
    await tester.pumpApp(const GuidebookPage(unitId: 'es_en.u1'));

    expect(find.text('We couldn\'t load the guidebook'), findsOneWidget);
    expect(find.text('Please try again.'), findsOneWidget);
    expect(find.byTooltip('Close guidebook'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    verify(() => cubit.load('es_en.u1')).called(2);
  });
}
