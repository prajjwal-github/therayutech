import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Schedules on-device reminders 15 and 5 minutes before an appointment.
/// Purely client-side (no backend / push) — works while the app is installed.
class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _channelId = 'appointment_reminders';
  static const String _channelName = 'Appointment Reminders';
  static const String _channelDesc =
      'Reminders shortly before your upcoming appointments';

  Future<void> init() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      // Therayu is an India-market app; reminders use IST.
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelId,
              _channelName,
              description: _channelDesc,
              importance: Importance.high,
            ),
          );
      _initialized = true;
    } catch (e) {
      debugPrint('LocalNotificationService.init failed: $e');
    }
  }

  /// Ask for notification permission (Android 13+ / iOS).
  Future<void> requestPermissions() async {
    await init();
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('LocalNotificationService.requestPermissions failed: $e');
    }
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

  Future<void> _scheduleAt({
    required int id,
    required DateTime when,
    required String title,
    required String body,
  }) async {
    final scheduled = tz.TZDateTime.from(when, tz.local);
    // Don't schedule reminders in the past.
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.local))) return;
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('LocalNotificationService._scheduleAt($id) failed: $e');
    }
  }

  /// Re-schedule reminders for the given appointments. Existing reminders are
  /// cleared first so repeated calls (e.g. on each list refresh) don't pile up.
  ///
  /// Each appointment gets two reminders: 15 minutes and 5 minutes before.
  Future<void> scheduleAppointmentReminders(
    List<AppointmentReminder> appointments,
  ) async {
    await init();
    await cancelAll();
    for (final a in appointments) {
      final base = a.appointmentId.abs() % 100000; // keep ids small & stable
      await _scheduleAt(
        id: base * 10 + 1,
        when: a.appointmentTime.subtract(const Duration(minutes: 15)),
        title: 'Upcoming appointment',
        body: '${a.label} in 15 minutes.',
      );
      await _scheduleAt(
        id: base * 10 + 2,
        when: a.appointmentTime.subtract(const Duration(minutes: 5)),
        title: 'Appointment starting soon',
        body: '${a.label} in 5 minutes.',
      );
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('LocalNotificationService.cancelAll failed: $e');
    }
  }
}

/// Minimal data the reminder scheduler needs, decoupled from app models.
class AppointmentReminder {
  final int appointmentId;
  final DateTime appointmentTime;

  /// Human-readable description, e.g. "Appointment with Priya Patel".
  final String label;

  const AppointmentReminder({
    required this.appointmentId,
    required this.appointmentTime,
    required this.label,
  });
}
