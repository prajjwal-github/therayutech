import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:therayu_doctor/utils/firebase_web_config.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/notifications_screen.dart';
import 'package:therayu_doctor/services/doctor_services.dart';

/// CR17: global navigator key so a tapped push can route without a
/// BuildContext. Wired into MaterialApp.navigatorKey.
final GlobalKey<NavigatorState> pushNavigatorKey =
    GlobalKey<NavigatorState>();

/// Background/terminated FCM handler. Must be a top-level function and is
/// invoked in a separate isolate, so Firebase has to be initialised again here.
/// Notification-type messages are drawn by the system automatically while the
/// app is backgrounded; this handler exists so data-only messages still wake
/// the app and are acknowledged.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Firebase Cloud Messaging integration — lets the doctor receive pushes
/// (incoming call, new appointment, chat message, shared document) even when
/// the app is closed. Complements the on-device [LocalNotificationService]
/// which only schedules local reminders.
/// Where browser push stands for this visitor (web only).
enum WebPushStatus {
  /// Not on web, not configured, or the browser can't do push.
  unavailable,

  /// iPhone/iPad Safari tab: push only works once the site is added to the
  /// Home Screen and opened from there.
  needsHomeScreen,

  /// Never asked — show the "Enable notifications" prompt.
  notAsked,
  granted,
  denied,
}

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _channelId = 'push_messages';
  static const String _channelName = 'Notifications';
  static const String _channelDesc =
      'Calls, appointments, messages and shared documents';

  /// Set up FCM: permission, the foreground display channel, and listeners for
  /// foreground messages + token refresh. Safe to call once at startup.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      // Browsers only allow the permission prompt from a tap (see
      // enableWebPush), and have no local-notification plugin.
      if (!kIsWeb) {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        // A local channel used only to draw a heads-up banner when a push
        // arrives while the app is in the foreground (FCM doesn't show one then).
        const initSettings = InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        );
        await _local.initialize(initSettings);
        await _local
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
      }

      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.instance.onTokenRefresh.listen(_sendToken);

      // CR17: route notification taps in every state to the notification feed.
      FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _handleTap(initial));
      }
    } catch (e) {
      debugPrint('PushNotificationService.init failed: $e');
    }
  }

  /// Fetch the device token and register it with the backend. Call at startup
  /// (covers an existing session) and again right after a successful login.
  Future<void> registerToken() async {
    try {
      // Browsers: only once the visitor has allowed notifications, and
      // tokens there require the VAPID key.
      if (kIsWeb && await webPushStatus() != WebPushStatus.granted) return;
      final token = await FirebaseMessaging.instance
          .getToken(vapidKey: kIsWeb ? webPushVapidKey : null);
      if (token != null && token.isNotEmpty) {
        await _sendToken(token);
      }
    } catch (e) {
      debugPrint('PushNotificationService.registerToken failed: $e');
    }
  }

  /// Web only: whether to offer the "Enable notifications" prompt.
  Future<WebPushStatus> webPushStatus() async {
    if (!kIsWeb || !webPushConfigured) return WebPushStatus.unavailable;
    try {
      if (!await FirebaseMessaging.instance.isSupported()) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? WebPushStatus.needsHomeScreen
            : WebPushStatus.unavailable;
      }
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();
      switch (settings.authorizationStatus) {
        case AuthorizationStatus.authorized:
        case AuthorizationStatus.provisional:
          return WebPushStatus.granted;
        case AuthorizationStatus.denied:
          return WebPushStatus.denied;
        case AuthorizationStatus.notDetermined:
          return WebPushStatus.notAsked;
      }
    } catch (e) {
      debugPrint('PushNotificationService.webPushStatus failed: $e');
      return WebPushStatus.unavailable;
    }
  }

  /// Web only: ask for permission and register this browser. Must be called
  /// from a tap — Safari ignores (and Chrome may block) prompts that aren't.
  Future<bool> enableWebPush() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final ok = settings.authorizationStatus == AuthorizationStatus.authorized;
      if (ok) await registerToken();
      return ok;
    } catch (e) {
      debugPrint('PushNotificationService.enableWebPush failed: $e');
      return false;
    }
  }

  /// Browsers don't draw a notification while the tab is in front, so show
  /// the push in-app instead.
  void _showWebSnack(RemoteMessage message, String title, String body) {
    final context = pushNavigatorKey.currentContext;
    if (context == null) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(body.isEmpty ? title : '$title\n$body'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => _handleTap(message),
        ),
      ),
    );
  }

  Future<void> _sendToken(String token) async {
    try {
      await DoctorServices().registerDeviceToken(token);
    } catch (e) {
      // Best-effort — not being logged in yet is expected on first launch.
      debugPrint('PushNotificationService._sendToken failed: $e');
    }
  }

  /// CR17: land a tapped push in the notification feed. The feed carries each
  /// item's own deep link (appointments, chat, documents, …).
  void _handleTap(RemoteMessage message) {
    try {
      pushNavigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const DoctorNotificationsScreen()),
      );
    } catch (e) {
      debugPrint('PushNotificationService._handleTap failed: $e');
    }
  }

  void _showForeground(RemoteMessage message) {
    final n = message.notification;
    final title = n?.title ?? message.data['title'] ?? 'Therayu';
    final body = n?.body ?? message.data['body'] ?? '';
    if (n == null && body.isEmpty) return;
    if (kIsWeb) {
      _showWebSnack(message, title, body);
      return;
    }
    try {
      _local.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('PushNotificationService._showForeground failed: $e');
    }
  }
}
