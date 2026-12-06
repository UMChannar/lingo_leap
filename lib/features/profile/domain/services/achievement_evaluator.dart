import 'package:lingo_leap/features/profile/domain/entities/achievement_progress.dart';

class AchievementEvaluator {
  const AchievementEvaluator();

  List<AchievementProgress> evaluate({
    required int lessonsCompleted,
    required int checkpointsCompleted,
    required int streakLongest,
    required int totalXp,
    required int wordsLearned,
  }) {
    return List.unmodifiable([
      AchievementProgress(
        id: AchievementId.firstLesson,
        current: lessonsCompleted.clamp(0, 1),
        target: 1,
      ),
      AchievementProgress(
        id: AchievementId.streak7,
        current: streakLongest.clamp(0, 7),
        target: 7,
      ),
      AchievementProgress(
        id: AchievementId.xp1000,
        current: totalXp.clamp(0, 1000),
        target: 1000,
      ),
      AchievementProgress(
        id: AchievementId.lessons5,
        current: lessonsCompleted.clamp(0, 5),
        target: 5,
      ),
      AchievementProgress(
        id: AchievementId.words20,
        current: wordsLearned.clamp(0, 20),
        target: 20,
      ),
      AchievementProgress(
        id: AchievementId.unitMaster,
        current: checkpointsCompleted.clamp(0, 1),
        target: 1,
      ),
    ]);
  }
}
