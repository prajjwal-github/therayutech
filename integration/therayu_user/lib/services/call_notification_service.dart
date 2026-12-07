import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:therayu_user/screens/incoming_call_screen.dart';
import 'package:therayu_user/services/push_notification_service.dart';

/// Delivers incoming consultation calls on mobile.
///
/// This used to hold the `/ws/notify` WebSocket open inside a
/// `flutter_foreground_task` isolate so a call could reach a backgrounded app.
/// Google Play rejected that twice. A service whose job is to sit and wait for
/// a call matches none of Android's declarable foreground-service types, and
/// Play's position is that an app already shipping FCM should use a push
/// instead. `dataSync` — what it was declared as — would also have broken on
/// Android 15, which caps that type at roughly six hours a day.
///
/// The backend already sends an `incoming_call` data push next to the socket
/// message (see `CallService.startCall`), carrying the same meetingId, wsUrl,
/// doctorName and doctorSpecialty, and with a title/body so Android shows a
/// heads-up notification while the app is backgrounded. So this listens to FCM
/// and keeps the same public surface the rest of the app already calls — no
/// foreground service, no persistent notification, no Play declaration.
class CallNotificationService {
  CallNotificationService._();

  /// Lets a push forward navigation into the running app.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Fires when the doctor cancels before the patient accepts.
  static final _cancelController = StreamController<void>.broadcast();
  static Stream<void> get callCancelled => _cancelController.stream;

  static StreamSubscription<RemoteMessage>? _foregroundSub;
  static StreamSubscription<RemoteMessage>? _openedSub;

  /// [start] runs again on every login; the launch push must only open once.
  static bool _initialHandled = false;

  /// Nothing to wire now the service isolate is gone. Kept so `main()` does not
  /// need a platform branch around it.
  static void initCommunicationPort() {}

  /// Begins listening for call pushes. Safe to call repeatedly.
  static Future<void> start() async {
    await stop();

    // App open and in front: the data message arrives here directly.
    _foregroundSub = FirebaseMessaging.onMessage.listen(_handle);
    // App backgrounded: Android shows the notification, and this fires when the
    // patient taps it.
    _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(_handle);

    // App was terminated and launched by tapping the call notification — the
    // payload that started us is only available this way.
    if (_initialHandled) return;
    _initialHandled = true;
    final RemoteMessage? launchedBy =
        await PushNotificationService.initialMessage();
    if (launchedBy != null) _handle(launchedBy);
  }

  /// Stops listening. Call on logout.
  static Future<void> stop() async {
    await _foregroundSub?.cancel();
    await _openedSub?.cancel();
    _foregroundSub = null;
    _openedSub = null;
  }

  /// No-op: the FCM device token is owned by [PushNotificationService], which
  /// re-registers it after login. Kept so the auth code can call this
  /// unconditionally on both platforms.
  static Future<void> updateToken(String token) async {}

  static void _handle(RemoteMessage message) {
    final Map<String, dynamic> data = message.data;
    final type = data['type'];

    if (type == 'incoming_call') {
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      navigator.push(
        MaterialPageRoute(
          builder: (_) => IncomingCallScreen(
            meetingId: data['meetingId'] as String? ?? '',
            wsUrl: data['wsUrl'] as String? ?? '',
            doctorName: data['doctorName'] as String? ?? 'Doctor',
            doctorSpecialty: data['doctorSpecialty'] as String? ?? '',
          ),
        ),
      );
    } else if (type == 'call_cancelled') {
      _cancelController.add(null);
      unawaited(PushNotificationService.dismissCallNotification(data));
    }
  }
}
