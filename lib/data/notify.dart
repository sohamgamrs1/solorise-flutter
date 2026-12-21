import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// System notifications: permission, the day-kept message, and the daily nudge.
class Notify {
  Notify._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'solorise',
      'Solorise',
      channelDescription: 'Streaks, kept days and reminders',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );

  static Future<void> _init() async {
    if (_ready) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    _ready = true;
  }

  /// Asks the system for permission. Returns true when it is granted.
  static Future<bool> ask() async {
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  static Future<void> dayKept(int streak, int cleared) async {
    await _init();
    await _plugin.show(
      1,
      'Day kept · $streak in a row',
      '$cleared quests cleared today. The record holds.',
      _details,
    );
  }

  static Future<void> freshStart() async {
    await _init();
    await _plugin.show(
      2,
      'A fresh start',
      'Yesterday slipped. Today is day one again — show up once.',
      _details,
    );
  }

  static Future<void> streakAtRisk(int streak) async {
    await _init();
    await _plugin.show(
      3,
      'Your $streak-day streak is waiting',
      'One quest is all it takes to keep it alive.',
      _details,
    );
  }

  static Future<void> freezerSpent() async {
    await _init();
    await _plugin.show(
      4,
      'A freezer was spent',
      'Yesterday was saved. Two left in the vault.',
      _details,
    );
  }

  /// One nudge a day, at the same hour the app was first opened.
  static Future<void> dailyReminder() async {
    await _init();
    await _plugin.periodicallyShow(
      10,
      'Solorise',
      'The day is not kept yet. One quest is enough to start.',
      RepeatInterval.daily,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> stopReminders() async {
    await _init();
    await _plugin.cancel(10);
  }
}
