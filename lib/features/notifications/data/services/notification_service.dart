import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Singleton wrapper around `flutter_local_notifications` handling permissions,
/// timezone-aware daily scheduling, and notification tap deep-linking.
class NotificationService {
  NotificationService._();

  /// Shared singleton instance.
  static final NotificationService instance = NotificationService._();

  /// Android notification channel identifier.
  static const String channelId = 'adhkar_reminders';

  /// Android notification channel display name.
  static const String channelName = 'تذكير الأذكار';

  /// Android notification channel description.
  static const String channelDescription =
      'تنبيهات يومية لأذكار الصباح والمساء والأذكار المخصصة.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;

  NotificationDetails get _defaultDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  /// Initializes timezone data, plugin settings, permissions, and tap routing.
  Future<void> init({GlobalKey<NavigatorState>? navigatorKey}) async {
    if (navigatorKey != null) {
      _navigatorKey = navigatorKey;
    }
    if (_initialized) {
      return;
    }

    tz_data.initializeTimeZones();
    try {
      final localTzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTzName));
    } on Object {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleResponse,
    );

    await requestPermissions();
    _initialized = true;
  }

  /// Explicitly requests OS notification permissions on iOS and Android 13+.
  Future<bool> requestPermissions() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await androidImpl?.requestNotificationsPermission() ?? true;
    final iosGranted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;

    return androidGranted && iosGranted;
  }

  /// Shows an immediate notification (useful for previews and quick alerts).
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _plugin.show(id, title, body, _defaultDetails, payload: payload);
  }

  /// Schedules a daily recurring timezone-aware notification at [time].
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    String? payload,
  }) async {
    final scheduledDate = _nextInstanceOfTime(time);
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      _defaultDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.wallClockTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  /// Cancels a single scheduled notification by [id].
  Future<void> cancel(int id) => _plugin.cancel(id);

  /// Cancels all scheduled and displayed notifications.
  Future<void> cancelAll() => _plugin.cancelAll();

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  void _handleResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      return;
    }
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      return;
    }
    if (payload.startsWith('category:')) {
      final slug = payload.replaceFirst('category:', '');
      navigator.pushNamed('/category', arguments: slug);
    }
  }
}
