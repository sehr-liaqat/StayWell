import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/medicine.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'medicine_reminders';
  static const _channelName = 'Medicine Reminders';

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Reminders to take your medicine',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);

    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Reminders to take your medicine',
        importance: Importance.high,
      ),
    );
  }

  /// Asks for the notification permission and the exact alarm permission.
  static Future<void> requestPermissions() async {
    try {
      await _android?.requestNotificationsPermission();
      await _android?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Permission request failed: $e');
    }
  }

  static Future<AndroidScheduleMode> _scheduleMode() async {
    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    return canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static tz.TZDateTime _nextInstance(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var d = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (d.weekday != weekday || !d.isAfter(now)) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  static Future<void> schedule(Medicine m) async {
    try {
      final mode = await _scheduleMode();
      for (final wd in m.days) {
        await _plugin.zonedSchedule(
          id: m.notifBase * 10 + wd,
          title: 'Time for your medicine',
          body: '${m.name} · ${m.dose}. Tap to open StayWell.',
          scheduledDate: _nextInstance(wd, m.hour, m.minute),
          notificationDetails: _details,
          androidScheduleMode: mode,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    } catch (e) {
      debugPrint('Scheduling failed: $e');
    }
  }

  static Future<void> cancel(Medicine m) async {
    try {
      for (var wd = 1; wd <= 7; wd++) {
        await _plugin.cancel(id: m.notifBase * 10 + wd);
      }
    } catch (e) {
      debugPrint('Cancel failed: $e');
    }
  }

  static Future<void> rescheduleAll(List<Medicine> medicines) async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Cancel all failed: $e');
    }
    for (final m in medicines) {
      await schedule(m);
    }
  }
}
