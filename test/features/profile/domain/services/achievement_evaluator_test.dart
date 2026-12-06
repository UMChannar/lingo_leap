import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/profile/domain/entities/achievement_progress.dart';
import 'package:lingo_leap/features/profile/domain/services/achievement_evaluator.dart';

void main() {
  const evaluator = AchievementEvaluator();

  test('evaluates all 6 achievements and marks unlocked thresholds', () {
    final list = evaluator.evaluate(
      lessonsCompleted: 5,
      checkpointsCompleted: 1,
      streakLongest: 7,
      totalXp: 1200,
      wordsLearned: 10,
    );

    final byId = {for (final a in list) a.id: a};
    expect(byId[AchievementId.firstLesson]!.unlocked, isTrue);
    expect(byId[AchievementId.streak7]!.unlocked, isTrue);
    expect(byId[AchievementId.xp1000]!.unlocked, isTrue);
    expect(byId[AchievementId.lessons5]!.unlocked, isTrue);
    expect(byId[AchievementId.unitMaster]!.unlocked, isTrue);
    expect(byId[AchievementId.words20]!.unlocked, isFalse);
    expect(byId[AchievementId.words20]!.progress, 0.5);
  });
}
