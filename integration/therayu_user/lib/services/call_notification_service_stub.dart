import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/screens/incoming_call_screen.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Web implementation — no foreground service exists in the browser, so the
/// `/ws/notify` WebSocket lives directly in the app while the tab is open.
/// Mirrors the mobile task isolate: JWT on the handshake, a keepalive ping
/// every 30s, and silent reconnects while the service is "started".
class CallNotificationService {
  CallNotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final _cancelController = StreamController<void>.broadcast();
  static Stream<void> get callCancelled => _cancelController.stream;

  static WebSocketChannel? _channel;
  static StreamSubscription<dynamic>? _sub;
  static Timer? _pingTimer;
  static Timer? _reconnectTimer;
  static bool _started = false;
  static bool _connecting = false;

  /// No communication port on web — nothing to initialize.
  static void initCommunicationPort() {}

  /// Opens the notify socket. Safe to call repeatedly.
  static Future<void> start() async {
    _started = true;
    await _connect();
    _pingTimer ??= Timer.periodic(const Duration(seconds: 30), (_) {
      final channel = _channel;
      if (channel == null) {
        _connect();
        return;
      }
      try {
        channel.sink.add(jsonEncode({'type': 'ping'}));
      } catch (_) {
        _scheduleReconnect();
      }
    });
  }

  /// Closes the socket. Call on logout.
  static Future<void> stop() async {
    _started = false;
    _pingTimer?.cancel();
    _pingTimer = null;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _sub?.cancel();
    _sub = null;
    await _channel?.sink.close();
    _channel = null;
  }

  /// The token is re-read from secure storage on every (re)connect, so a
  /// refreshed token is picked up automatically — nothing to push here.
  static Future<void> updateToken(String token) async {}

  static Future<void> _connect() async {
    if (!_started || _connecting || _channel != null) return;
    _connecting = true;
    try {
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: 'accessToken');
      if (token == null || token.isEmpty) return;

      final base = AppConstant.baseDoctorUrl;
      final wsBase = base.startsWith('https')
          ? base.replaceFirst('https', 'wss')
          : base.replaceFirst('http', 'ws');
      final uri = Uri.parse('$wsBase/ws/notify?token=$token');

      final channel = WebSocketChannel.connect(uri);
      await channel.ready;
      if (!_started) {
        await channel.sink.close();
        return;
      }
      _channel = channel;
      _sub = channel.stream.listen(
        _onMessage,
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );
    } catch (_) {
      _channel = null;
      _scheduleReconnect();
    } finally {
      _connecting = false;
    }
  }

  static void _scheduleReconnect() {
    _sub?.cancel();
    _sub = null;
    _channel = null;
    if (!_started) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), _connect);
  }

  static void _onMessage(dynamic raw) {
    if (raw is! String) return;
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final type = msg['type'];

    if (type == 'incoming_call') {
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      navigator.push(
        MaterialPageRoute(
          builder: (_) => IncomingCallScreen(
            meetingId: msg['meetingId'] as String? ?? '',
            wsUrl: msg['wsUrl'] as String? ?? '',
            doctorName: msg['doctorName'] as String? ?? 'Doctor',
            doctorSpecialty: msg['doctorSpecialty'] as String? ?? '',
          ),
        ),
      );
    } else if (type == 'call_cancelled') {
      _cancelController.add(null);
    }
  }
}
