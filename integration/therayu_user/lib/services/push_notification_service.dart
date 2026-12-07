import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:therayu_user/utils/firebase_web_config.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/call_notification_service.dart'
    if (dart.library.html) 'package:therayu_user/services/call_notification_service_stub.dart';

/// Background/terminated FCM handler. Must be a top-level function; it runs in
/// a separate isolate so Firebase has to be initialised again here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  // The doctor hung up before the patient answered: take the ringing call
  // notification out of the tray so it can't be tapped into a dead call.
  if (message.data['type'] == 'call_cancelled') {
    await PushNotificationService.dismissCallNotification(message.data);
  }
}

/// Firebase Cloud Messaging integration — lets the patient receive pushes
/// (appointment confirmations/reminders, doctor messages, shared documents)
/// even when the app is closed.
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

  static Future<RemoteMessage?>? _initialMessage;

  /// The push whose tap launched the app from terminated, if any. FCM only
  /// hands this out once, so every caller shares this one lookup —
  /// [CallNotificationService] needs it for incoming calls, [init] for the rest.
  static Future<RemoteMessage?> initialMessage() =>
      _initialMessage ??= FirebaseMessaging.instance.getInitialMessage();

  /// Incoming-call pushes and their cancellations belong to
  /// [CallNotificationService]; the generic banner/feed handling skips them.
  static bool isCallMessage(RemoteMessage message) {
    final type = message.data['type'];
    return type == 'incoming_call' || type == 'call_cancelled';
  }

  /// Remove the system-drawn incoming-call notification. The backend tags it
  /// `call_<appointmentId>` and FCM posts tagged notifications with id 0.
  static Future<void> dismissCallNotification(Map<String, dynamic> data) async {
    final tag = data['tag'] as String? ??
        (data['appointmentId'] != null ? 'call_${data['appointmentId']}' : null);
    if (tag == null) return;
    try {
      await FlutterLocalNotificationsPlugin().cancel(0, tag: tag);
    } catch (e) {
      debugPrint('PushNotificationService.dismissCallNotification failed: $e');
    }
  }

  static const String _channelId = 'push_messages';
  static const String _channelName = 'Notifications';
  static const String _channelDesc =
      'Appointments, messages and shared documents';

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

      // CR17: handle taps so a notification opens the app to a useful place in
      // every state.
      //  - background → foreground: onMessageOpenedApp
      //  - terminated (closed) launch: getInitialMessage
      //  - foreground (our own local notification): payload callback below
      FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);
      final initial = await initialMessage();
      if (initial != null && !isCallMessage(initial)) {
        // Defer until the first frame so the navigator exists.
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _handleTap(initial));
      }
    } catch (e) {
      debugPrint('PushNotificationService.init failed: $e');
    }
  }

  /// Route a tapped notification to a sensible destination. Everything lands in
  /// the in-app notification feed (which carries its own per-item deep links);
  /// call pushes are left to [CallNotificationService].
  void _handleTap(RemoteMessage message) {
    if (isCallMessage(message)) return;
    try {
      // Land in the in-app notification feed, which carries its own per-item
      // deep links (appointments, documents, lab, etc.). Incoming-call pushes
      // are handled separately by CallNotificationService.
      CallNotificationService.navigatorKey.currentState
          ?.pushNamed('notifications');
    } catch (e) {
      debugPrint('PushNotificationService._handleTap failed: $e');
    }
  }

  /// Fetch the device token and register it with the backend. Call at startup
  /// (existing session) and again right after a successful login.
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
    final context = CallNotificationService.navigatorKey.currentContext;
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
      await ApiService().registerDeviceToken(token);
    } catch (e) {
      debugPrint('PushNotificationService._sendToken failed: $e');
    }
  }

  void _showForeground(RemoteMessage message) {
    // CallNotificationService opens the call screen itself — a banner on top
    // of it would only duplicate the ring.
    if (isCallMessage(message)) return;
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
