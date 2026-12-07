import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

enum SignalType { peerJoined, waiting, offer, answer, iceCandidate, endCall, peerDisconnected, unknown }

class SignalMessage {
  final SignalType type;
  final Map<String, dynamic> data;
  SignalMessage(this.type, this.data);
}

class SignalingService {
  WebSocketChannel? _channel;
  final _controller = StreamController<SignalMessage>.broadcast();

  String? _wsUrl;
  String? _roomId;
  String? _role;
  String? _token;

  int _retryCount = 0;
  static const int _maxRetries = 5;
  Timer? _retryTimer;
  bool _disposed = false;

  Stream<SignalMessage> get messages => _controller.stream;

  void connect(String wsUrl, String roomId, String role, {String? token}) {
    _wsUrl = _forceSecureScheme(wsUrl);
    _roomId = roomId;
    _role = role;
    _token = token;
    _retryCount = 0;
    _connect();
  }

  /// Browsers block ws:// from an HTTPS page (mixed content), and every
  /// non-local signaling endpoint sits behind TLS anyway — so upgrade a
  /// server-provided ws:// URL to wss://. Local dev hosts are left alone.
  static String _forceSecureScheme(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    if (url.startsWith('ws://') && !localHosts.contains(host)) {
      return url.replaceFirst('ws://', 'wss://');
    }
    return url;
  }

  void _connect() {
    if (_disposed) return;
    final uri = Uri.parse(_token != null ? '$_wsUrl?token=$_token' : _wsUrl!);
    _channel = WebSocketChannel.connect(uri);

    _channel!.stream.listen(
      (raw) {
        _retryCount = 0; // reset on successful message
        final data = jsonDecode(raw as String) as Map<String, dynamic>;
        _controller.add(SignalMessage(_parseType(data['type'] as String), data));
      },
      onError: (e) {
        _controller.addError(e);
        _scheduleReconnect();
      },
      onDone: () {
        // The socket closing is NOT the same as the peer hanging up — a
        // transient drop (server restart, network blip, idle close ~2s after
        // connect) must not end the call. Reconnect silently; only signal a
        // real disconnect once all retries are exhausted. A genuine hang-up
        // still arrives via the explicit `end_call` / `peer_disconnected`
        // server message handled above.
        if (!_disposed) _scheduleReconnect();
      },
    );

    send({'type': 'join', 'roomId': _roomId, 'role': _role});
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    if (_retryCount >= _maxRetries) {
      // Given up reconnecting — now it's a genuine disconnect.
      _controller.add(SignalMessage(SignalType.peerDisconnected, {}));
      return;
    }
    _retryCount++;
    // Exponential backoff: 1s, 2s, 4s, 8s, 16s
    final delay = Duration(seconds: 1 << (_retryCount - 1));
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, _connect);
  }

  void send(Map<String, dynamic> message) => _channel?.sink.add(jsonEncode(message));

  void sendOffer(Map<String, dynamic> sdp) => send({'type': 'offer', 'sdp': jsonEncode(sdp)});
  void sendAnswer(Map<String, dynamic> sdp) => send({'type': 'answer', 'sdp': jsonEncode(sdp)});
  void sendIceCandidate(Map<String, dynamic> c) => send({'type': 'ice_candidate', 'candidate': jsonEncode(c)});
  void sendEndCall() => send({'type': 'end_call'});

  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _channel?.sink.close();
    _controller.close();
  }

  SignalType _parseType(String type) {
    switch (type) {
      case 'peer_joined': return SignalType.peerJoined;
      case 'waiting': return SignalType.waiting;
      case 'offer': return SignalType.offer;
      case 'answer': return SignalType.answer;
      case 'ice_candidate': return SignalType.iceCandidate;
      case 'end_call': return SignalType.endCall;
      case 'peer_disconnected': return SignalType.peerDisconnected;
      default: return SignalType.unknown;
    }
  }
}
