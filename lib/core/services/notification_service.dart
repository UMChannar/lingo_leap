abstract interface class NotificationService {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> scheduleDailyReminder({required int hour, required int minute});

  Future<void> scheduleStreakAtRiskReminder();

  Future<void> cancelAllReminders();
}
