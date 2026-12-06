import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:lingo_leap/core/services/notification_service.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const int _dailyReminderId = 1001;
  static const int _streakRiskReminderId = 1002;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'lingo_leap_reminders',
        'Daily reminders',
        channelDescription: 'Daily study and streak-at-risk reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidDetails,
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

      const initSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (error, stackTrace) {
      AppLogger.warning(
        'NotificationService initialize failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return (await android.requestNotificationsPermission()) ?? true;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        return (await ios.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            )) ??
            true;
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Notification permission request failed',
        error,
        stackTrace,
      );
      return false;
    }
  }

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await initialize();
    try {
      await _plugin.zonedSchedule(
        id: _dailyReminderId,
        title: 'Time to practice Spanish!',
        body: 'Keep your Lingo Leap streak alive with a quick 5-minute lesson.',
        scheduledDate: _nextInstanceOf(hour, minute),
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error, stackTrace) {
      AppLogger.warning('Scheduling daily reminder failed', error, stackTrace);
    }
  }

  @override
  Future<void> scheduleStreakAtRiskReminder() async {
    await initialize();
    try {
      await _plugin.zonedSchedule(
        id: _streakRiskReminderId,
        title: 'Don’t lose your streak!',
        body: 'Finish one quick lesson before midnight to keep your streak.',
        scheduledDate: _nextInstanceOf(20, 0),
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Scheduling streak-at-risk reminder failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<void> cancelAllReminders() async {
    try {
      await _plugin.cancel(id: _dailyReminderId);
      await _plugin.cancel(id: _streakRiskReminderId);
    } catch (error, stackTrace) {
      AppLogger.warning('Canceling reminders failed', error, stackTrace);
    }
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
