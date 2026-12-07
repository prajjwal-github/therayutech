import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    // Without a local location, tz.local is UTC and wall-clock reminders
    // (e.g. daily pill reminders) fire at the wrong hour. India-market app.
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
          android: androidSettings, iOS: iosSettings),
    );
    _initialized = true;
  }

  static Future<void> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    // Needed so daily medicine reminders fire exactly on time (Android 12).
    // Auto-granted via USE_EXACT_ALARM on Android 13+.
    try {
      await android?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  /// Schedule a daily pill reminder at [hour]:[minute] (24-hour).
  /// [id] must be unique per pill. [title] is the medicine name.
  static Future<void> scheduleDailyPillReminder({
    required int id,
    required String title,
    required String body,
    int hour = 8,
    int minute = 0,
  }) async {
    if (!_initialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'pill_reminder_channel',
      'Pill Reminders',
      channelDescription: 'Daily medication reminders',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
        android: androidDetails, iOS: iosDetails);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('NotificationService: failed to schedule id=$id: $e');
    }
  }

  /// Schedule a daily reminder to do today's assigned exercises, at
  /// [hour]:[minute]. Uses a single fixed id (900) so it self-replaces.
  static Future<void> scheduleDailyExerciseReminder({
    int hour = 9,
    int minute = 0,
    String? body,
  }) async {
    if (!_initialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'exercise_reminder_channel',
      'Exercise Reminders',
      channelDescription: 'Daily reminder to do your prescribed exercises',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        900,
        'Time for your exercises',
        body ?? "Don't forget today's prescribed exercises. Consult your "
            'doctor if anything hurts.',
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('NotificationService: exercise reminder failed: $e');
    }
  }

  /// Cancel the daily exercise reminder (e.g. when no exercises are assigned).
  static Future<void> cancelExerciseReminder() async {
    await _plugin.cancel(900);
  }

  /// Schedule a one-time reminder [minutesBefore] minutes before
  /// [appointmentTime]. [id] must be unique per appointment+offset.
  static Future<void> scheduleAppointmentReminder({
    required int id,
    required String providerName,
    required DateTime appointmentTime,
    int minutesBefore = 15,
  }) async {
    if (!_initialized) await initialize();

    final reminderTime =
        appointmentTime.subtract(Duration(minutes: minutesBefore));
    if (!reminderTime.isAfter(DateTime.now())) return; // already past

    const androidDetails = AndroidNotificationDetails(
      'appointment_reminder_channel',
      'Appointment Reminders',
      channelDescription: 'Reminders before your appointment',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
        android: androidDetails, iOS: iosDetails);

    final scheduled = tz.TZDateTime.from(reminderTime, tz.local);

    try {
      await _plugin.zonedSchedule(
        id,
        'Appointment in $minutesBefore minutes',
        'Your consultation with $providerName starts soon.',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('NotificationService: reminder schedule failed id=$id: $e');
    }
  }

  /// Schedule a follow-up recall [days] after a completed appointment,
  /// reminding the patient to book their next session. [id] must be unique
  /// per appointment (use the recall id range). Skipped if the recall time
  /// is already in the past.
  static Future<void> scheduleFollowUpRecall({
    required int id,
    required String providerName,
    required DateTime appointmentTime,
    int days = 7,
  }) async {
    if (!_initialized) await initialize();

    final recallTime = appointmentTime.add(Duration(days: days));
    if (!recallTime.isAfter(DateTime.now())) return; // window passed

    const androidDetails = AndroidNotificationDetails(
      'followup_recall_channel',
      'Follow-up Reminders',
      channelDescription: 'Reminders to book your next session',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    final scheduled = tz.TZDateTime.from(recallTime, tz.local);

    try {
      await _plugin.zonedSchedule(
        id,
        'Time to book your follow-up',
        'It\'s been a week since your session with $providerName. '
            'Book your next appointment to stay on track.',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('NotificationService: recall schedule failed id=$id: $e');
    }
  }

  /// Cancel a scheduled notification by id.
  static Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  /// Cancel all scheduled notifications.
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ── Notification ID ranges (central scheduler convention) ──────────────
  // 1000–1099  : daily pill reminders
  // 2000–11999 : appointment 15-minute reminders
  // 102000+    : appointment 5-minute reminders
  // Each type cancels only its own range so the schedulers never wipe each
  // other (previously cancelAll() in the pill flow deleted appointment
  // reminders, and vice-versa).

  /// Cancel only the pill-reminder range (not appointments).
  static Future<void> cancelPillReminders() async {
    for (int id = 1000; id < 1100; id++) {
      await _plugin.cancel(id);
    }
  }

  /// Cancel a single pill reminder, so it can be rescheduled at a new time.
  static Future<void> cancelPillReminder(int id) async {
    await _plugin.cancel(id);
  }
}
