import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 初始化時區
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // 處理點擊通知後的行為
      },
    );
  }

  Future<void> scheduleTaskNotification(Task task) async {
    if (task.dueDate == null || task.isCompleted) return;

    // 如果過期了就不排程
    if (task.dueDate!.isBefore(DateTime.now())) return;

    final int notificationId = task.id.hashCode;

    await _notificationsPlugin.zonedSchedule(
      notificationId,
      '任務提醒：${task.title}',
      task.description ?? '您有一個待辦任務即將到期',
      tz.TZDateTime.from(task.dueDate!, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          '任務提醒',
          channelDescription: '用於待辦事項的到期提醒',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: _getMatchComponents(task.repeatRule),
    );
  }

  DateTimeComponents? _getMatchComponents(RepeatRule rule) {
    switch (rule) {
      case RepeatRule.daily:
        return DateTimeComponents.time;
      case RepeatRule.weekly:
        return DateTimeComponents.dayOfWeekAndTime;
      case RepeatRule.monthly:
        return DateTimeComponents.dayOfMonthAndTime;
      case RepeatRule.none:
      default:
        return null;
    }
  }

  Future<void> cancelNotification(String taskId) async {
    await _notificationsPlugin.cancel(taskId.hashCode);
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
