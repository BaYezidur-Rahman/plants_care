import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;
import '../data/models/task_model.dart';
import '../data/models/compost_model.dart';
import '../data/models/weather_model.dart';

class NotificationController extends GetxController {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isSupported = false;

  @override
  void onInit() {
    super.onInit();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS) {
      return;
    }
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings =
          InitializationSettings(android: androidSettings, iOS: iosSettings);
      await _notificationsPlugin.initialize(settings);
      _isSupported = true;
    } catch (_) {
      _isSupported = false;
    }
  }

  Future<void> scheduleTaskReminder(TaskModel task) async {
    if (!_isSupported) return;
    try {
      final scheduledDate = task.scheduledDate;
      final scheduledTime = tz.TZDateTime(
        tz.local,
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        8,
        0,
      );

      if (scheduledTime.isBefore(DateTime.now())) return;

      await _notificationsPlugin.zonedSchedule(
        task.id.hashCode,
        task.titleBn,
        '${task.plantNameBn} এর যত্নের সময় হয়েছে',
        scheduledTime,
        _notificationDetails('plant_care'),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> scheduleMorningDigest() async {
    if (!_isSupported) return;
    try {
      final now = DateTime.now();
      var scheduledDate =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, 7, 0);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notificationsPlugin.zonedSchedule(
        999,
        'শুভ সকাল! 🌿',
        'আজ আপনার বাগানে কিছু কাজ আছে। রুটিনটি দেখে নিন।',
        scheduledDate,
        _notificationDetails('morning_digest'),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  Future<void> rescheduleOnWeather(WeatherModel weather) async {
    if (!_isSupported) return;
    if (weather.rainProbability > 60) {
      await showInstantNotification(
        id: 998,
        title: 'বৃষ্টির পূর্বাভাস ☔',
        body: 'আজ বৃষ্টির সম্ভাবনা বেশি, পানি দেওয়ার কাজ আগামীকালের জন্য সরানো হয়েছে।',
      );
    }
  }

  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_isSupported) return;
    try {
      await _notificationsPlugin.show(
        id,
        title,
        body,
        _notificationDetails('instant'),
      );
    } catch (_) {}
  }

  Future<void> scheduleCompostReady(CompostModel batch) async {
    if (!_isSupported || batch.isReady) return;
    try {
      if (batch.expectedReadyDate.isBefore(DateTime.now())) return;
      await _notificationsPlugin.zonedSchedule(
        batch.id.hashCode,
        'কম্পোস্ট তৈরি! 🌱',
        'আপনার ${batch.name} কম্পোস্ট এখন ব্যবহারের জন্য প্রস্তুত।',
        tz.TZDateTime.from(batch.expectedReadyDate, tz.local),
        _notificationDetails('compost'),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelNotification(int id) async {
    if (!_isSupported) return;
    try {
      await _notificationsPlugin.cancel(id);
    } catch (_) {}
  }

  Future<void> cancelAllNotifications() async {
    if (!_isSupported) return;
    try {
      await _notificationsPlugin.cancelAll();
    } catch (_) {}
  }

  NotificationDetails _notificationDetails(String channelId) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelId.capitalizeFirst ?? channelId,
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }
}
