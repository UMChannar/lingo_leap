import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_gaze.dart';
import 'package:lingo_leap/core/widgets/mascot/hop_mascot.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/daily_goal_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/language_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/level_step.dart';
import 'package:lingo_leap/features/onboarding/presentation/widgets/reason_step.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  HopMascot mascot(WidgetTester tester) =>
      tester.widget<HopMascot>(find.byType(HopMascot));

  testWidgets('language step looks at the viewer', (tester) async {
    await tester.pumpApp(
      LanguageStep(selected: CourseLanguage.spanish, onSelected: (_) {}),
    );
    expect(mascot(tester).gaze, HopGaze.center);
  });

  testWidgets('reason step looks to the right', (tester) async {
    await tester.pumpApp(
      ReasonStep(
        course: CourseLanguage.spanish,
        selected: null,
        onSelected: (_) {},
      ),
    );
    expect(mascot(tester).gaze, HopGaze.right);
  });

  testWidgets('level step looks at the viewer', (tester) async {
    await tester.pumpApp(
      LevelStep(
        course: CourseLanguage.spanish,
        selected: StartLevel.scratch,
        onSelected: (_) {},
      ),
    );
    expect(mascot(tester).gaze, HopGaze.center);
  });

  testWidgets('daily goal step looks at the viewer with cheeks', (
    tester,
  ) async {
    await tester.pumpApp(
      DailyGoalStep(selected: DailyGoal.casual, onSelected: (_) {}),
    );
    expect(mascot(tester).gaze, HopGaze.center);
    expect(mascot(tester).showCheeks, isTrue);
  });
}
