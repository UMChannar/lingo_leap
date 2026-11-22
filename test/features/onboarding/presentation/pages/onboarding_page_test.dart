import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/widgets/app_button.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:lingo_leap/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockComplete extends Mock implements CompleteOnboarding {}

class _MockOnboardingCubit extends MockCubit<OnboardingState>
    implements OnboardingCubit {}

void main() {
  tearDown(() => sl.reset());

  VoidCallback? continueHandler(WidgetTester tester) => tester
      .widget<AppButton>(find.widgetWithText(AppButton, 'CONTINUE'))
      .onPressed;

  testWidgets('step 1 exposes "Step 1 of 5" semantics', (tester) async {
    sl.registerFactory<OnboardingCubit>(() => OnboardingCubit(_MockComplete()));
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const OnboardingPage());
    expect(find.bySemanticsLabel('Step 1 of 5'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('CONTINUE on the reason step needs a reason first', (
    tester,
  ) async {
    sl.registerFactory<OnboardingCubit>(() => OnboardingCubit(_MockComplete()));
    await tester.pumpApp(const OnboardingPage());

    expect(continueHandler(tester), isNotNull);
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    expect(find.text('Travel'), findsOneWidget);
    expect(continueHandler(tester), isNull);

    await tester.tap(find.text('Travel'));
    await tester.pumpAndSettle();
    expect(continueHandler(tester), isNotNull);
  });

  testWidgets('a failure state shows the failure message in a snackbar', (
    tester,
  ) async {
    final cubit = _MockOnboardingCubit();
    const initial = OnboardingState(step: OnboardingStep.reminder);
    whenListen(
      cubit,
      Stream.fromIterable([
        initial.copyWith(
          status: OnboardingStatus.failure,
          failure: const CacheFailure('Could not save. Try again.'),
        ),
      ]),
      initialState: initial,
    );
    when(cubit.close).thenAnswer((_) async {});
    sl.registerFactory<OnboardingCubit>(() => cubit);

    await tester.pumpApp(const OnboardingPage());
    await tester.pump();

    expect(find.text('Could not save. Try again.'), findsOneWidget);
  });
}
