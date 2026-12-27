import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/app_tips.dart';
import '../../core/utils/sleep_utils.dart';
import '../models/reminder_settings.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int _bedtimeId = 101;
  static const int _wakeId = 102;
  static const int _dailyTipId = 103;
  static const int _testId = 999;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  Future<bool> requestPermission() async {
    try {
      await init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (e) {
      debugPrint('Permission request error: $e');
      return false;
    }
  }

  Future<void> applySettings(ReminderSettings settings) async {
    try {
      await init();
      await cancelAll();

      if (settings.bedtimeEnabled) {
        final t = SleepUtils.parseStorageTime(settings.bedtimeTime);
        await _scheduleDaily(
          id: _bedtimeId,
          title: 'Time to Wind Down',
          body:
              'Your bedtime is approaching. Dim the lights and put your phone aside for restful sleep.',
          hour: t.hour,
          minute: t.minute,
        );
      }

      if (settings.wakeEnabled) {
        final t = SleepUtils.parseStorageTime(settings.wakeTime);
        await _scheduleDaily(
          id: _wakeId,
          title: 'Good Morning from Sleep Pilot',
          body:
              'Time to wake up! Open Sleep Pilot to log last night’s sleep and start your day fresh.',
          hour: t.hour,
          minute: t.minute,
        );
      }

      if (settings.dailyTipEnabled) {
        final t = SleepUtils.parseStorageTime(settings.dailyTipTime);
        final tip = AppTips.getTipForToday();
        await _scheduleDaily(
          id: _dailyTipId,
          title: 'Daily Sleep Tip: ${tip.title}',
          body: tip.description,
          hour: t.hour,
          minute: t.minute,
        );
      }
    } catch (e) {
      debugPrint('applySettings error: $e');
    }
  }

  Future<void> _scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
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

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'sleep_pilot_reminders',
        'Sleep Pilot Reminders',
        channelDescription:
            'Daily bedtime, wake-up, and healthy sleep tip reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> sendTestNotification() async {
    try {
      await init();
      await requestPermission();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'sleep_pilot_reminders',
          'Sleep Pilot Reminders',
          channelDescription:
              'Daily bedtime, wake-up, and healthy sleep tip reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        _testId,
        'Sleep Pilot Reminder Active',
        'Your notifications are working properly. Sweet dreams!',
        details,
      );
    } catch (e) {
      debugPrint('sendTestNotification error: $e');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('cancelAll error: $e');
    }
  }
}
