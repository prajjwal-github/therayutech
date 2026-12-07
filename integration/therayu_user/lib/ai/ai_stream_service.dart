import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'ai_channel.dart';
import 'frame_capture.dart';
import 'pose_frame.dart';
import 'pose_interpolator.dart';

/// ============================================================================
/// AI STREAM (patient app)
/// ============================================================================
/// While the doctor has AI analysis switched on, this sends small frames from
/// the call's camera to the AI server over one open WebSocket and gets back
/// numbers (body points, angles, guidance), never pictures.
///
/// Each result is used twice:
///   * drawn on the patient's own self-view (skeleton and angles only), and
///   * handed to [onResult], which forwards it untouched to the doctor over
///     the call's "ai" data channel.
///
/// WHY IT IS FAST
///   * One socket stays open; there is no HTTP request per frame.
///   * At most two frames are in flight. A new frame is only taken when there
///     is room, so the server never works on an old picture and nothing queues
///     up behind a slow network.
///   * Frames are ~320 px JPEGs (10-15 KB), not full photos.
///   * Hand tracking is off for call connections, which roughly halves the
///     server's time per frame.
/// ============================================================================
class AiStreamService {
  AiStreamService({
    required this.serverUrl,
    required this.tokenProvider,
    required this.onResult,
    required this.onServerMessage,
    required this.onState,
  });

  /// e.g. wss://ai.therayu.com/ws
  final String serverUrl;
  final Future<String?> Function() tokenProvider;

  /// Raw JSON text of each pose result, for the doctor.
  final void Function(String json) onResult;

  /// Any other message from the AI server (acks, errors), for the doctor.
  final void Function(Map<String, dynamic> msg) onServerMessage;
  final void Function(AiState state, String? detail) onState;

  /// Latest result, for the patient's own overlay.
  final ValueNotifier<PoseFrame?> latest = ValueNotifier<PoseFrame?>(null);
  final PoseInterpolator interpolator = PoseInterpolator();

  static const int _maxInFlight = 2;
  static const Duration _minFrameGap = Duration(milliseconds: 80); // ~12 fps cap
  static const Duration _inFlightTimeout = Duration(milliseconds: 700);

  WebSocketChannel? _socket;
  StreamSubscription<dynamic>? _socketSub;
  FrameCapture? _capture;
  bool _running = false;
  int _generation = 0;
  int _seq = 0;
  int _reconnects = 0;
  String _mode = 'UPPER_BODY';
  final Map<int, DateTime> _inFlight = <int, DateTime>{};
  Completer<void>? _room;

  bool get isRunning => _running;

  Future<void> start(MediaStream stream, {String? mode}) async {
    if (mode != null) _mode = mode;
    if (_running) return;
    _running = true;
    _reconnects = 0;
    _capture?.dispose();
    _capture = FrameCapture(stream, targetWidth: 320);
    await _connect(initial: true);
  }

  Future<void> stop() async {
    _running = false;
    _generation++;
    await _closeSocket();
    _capture?.dispose();
    _capture = null;
    _inFlight.clear();
    latest.value = null;
    interpolator.reset();
    onState(AiState.off, null);
  }

  /// Forwards a control message from the doctor to the AI server.
  void sendControl(Map<String, dynamic> msg) {
    final type = msg['type'];
    if (type is! String || !AiChannel.forwardable.contains(type)) return;
    if (type == 'set_mode' && msg['mode'] is String) {
      _mode = (msg['mode'] as String).toUpperCase();
    }
    try {
      _socket?.sink.add(jsonEncode(msg));
    } catch (e) {
      debugPrint('[AI] control send failed: $e');
    }
  }

  Future<void> dispose() async {
    await stop();
    latest.dispose();
    interpolator.dispose();
  }

  // --------------------------------------------------------------------------

  Future<void> _connect({required bool initial}) async {
    final gen = ++_generation;
    onState(initial ? AiState.connecting : AiState.reconnecting, null);

    final token = await tokenProvider();
    if (!_running || gen != _generation) return;

    final base = Uri.parse(serverUrl);
    final uri = base.replace(queryParameters: <String, String>{
      ...base.queryParameters,
      'format': 'call',
      if (token != null && token.isNotEmpty) 'token': token,
    });

    try {
      final socket = WebSocketChannel.connect(uri);
      await socket.ready.timeout(const Duration(seconds: 8));
      if (!_running || gen != _generation) {
        socket.sink.close();
        return;
      }
      _socket = socket;
      _inFlight.clear();
      _socketSub = socket.stream.listen(
        _onMessage,
        onError: (Object e) => _onClosed(gen, 'socket error: $e'),
        onDone: () => _onClosed(gen, _closeReason(socket)),
        cancelOnError: true,
      );
      _reconnects = 0;
      onState(AiState.running, null);
      unawaited(_pump(gen));
    } catch (e) {
      // The server refuses a bad or expired login before the upgrade, which
      // shows up here as an HTTP 403.
      _onClosed(
        gen,
        '$e'.contains('403')
            ? 'login rejected by the AI server'
            : 'could not reach the AI server: $e',
      );
    }
  }

  String _closeReason(WebSocketChannel socket) {
    final code = socket.closeCode;
    if (code == 1008) return 'login rejected by the AI server';
    return 'AI server closed the connection${code != null ? ' ($code)' : ''}';
  }

  void _onClosed(int gen, String detail) {
    if (gen != _generation) return;
    _socketSub?.cancel();
    _socketSub = null;
    _socket = null;
    _room?.complete();
    _room = null;
    if (!_running) return;

    // A rejected login will not fix itself by retrying.
    if (detail.startsWith('login rejected') || _reconnects >= 5) {
      _running = false;
      onState(AiState.failed, detail);
      return;
    }
    _reconnects++;
    onState(AiState.reconnecting, detail);
    final wait = Duration(seconds: 1 << (_reconnects - 1)); // 1, 2, 4, 8, 16 s
    Future<void>.delayed(wait, () {
      if (_running && gen == _generation) _connect(initial: false);
    });
  }

  Future<void> _closeSocket() async {
    await _socketSub?.cancel();
    _socketSub = null;
    try {
      await _socket?.sink.close();
    } catch (_) {}
    _socket = null;
    _room?.complete();
    _room = null;
  }

  Future<void> _pump(int gen) async {
    var lastSent = DateTime.fromMillisecondsSinceEpoch(0);
    while (_running && gen == _generation && _socket != null) {
      _expireInFlight();
      if (_inFlight.length >= _maxInFlight) {
        _room = Completer<void>();
        await _room!.future.timeout(_inFlightTimeout, onTimeout: () {});
        _room = null;
        continue;
      }

      final gap = DateTime.now().difference(lastSent);
      if (gap < _minFrameGap) {
        await Future<void>.delayed(_minFrameGap - gap);
      }

      final capture = _capture;
      if (capture == null) break;
      CapturedFrame? frame;
      try {
        frame = await capture.grab();
      } catch (e) {
        debugPrint('[AI] frame grab failed: $e');
      }
      if (!_running || gen != _generation) break;
      if (frame == null) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        continue;
      }

      final seq = ++_seq;
      try {
        _socket?.sink.add(packFrame(frame, seq: seq, mode: _mode));
        _inFlight[seq] = DateTime.now();
        lastSent = DateTime.now();
      } catch (e) {
        debugPrint('[AI] frame send failed: $e');
      }
    }
  }

  void _expireInFlight() {
    final now = DateTime.now();
    _inFlight.removeWhere((_, sent) => now.difference(sent) > _inFlightTimeout);
  }

  /// [uint32 LE header length][JSON header][JPEG bytes] — the AI server's
  /// frame format.
  @visibleForTesting
  static Uint8List packFrame(CapturedFrame frame,
      {required int seq, required String mode}) {
    final header = utf8.encode(jsonEncode(<String, dynamic>{
      'w': frame.width,
      'h': frame.height,
      'fmt': 'jpeg',
      'rot': 0,
      'mirror': false,
      'mode': mode,
      'seq': seq,
    }));
    final out = Uint8List(4 + header.length + frame.jpeg.length);
    ByteData.sublistView(out).setUint32(0, header.length, Endian.little);
    out.setRange(4, 4 + header.length, header);
    out.setRange(4 + header.length, out.length, frame.jpeg);
    return out;
  }

  void _onMessage(dynamic data) {
    if (data is! String) return;
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    if (msg['type'] != 'pose') {
      onServerMessage(msg);
      return;
    }

    final seq = (msg['seq'] as num?)?.toInt() ?? -1;
    // Results come back in order, so anything older is no longer in flight.
    _inFlight.removeWhere((s, _) => s <= seq);
    if (_room != null && !_room!.isCompleted) _room!.complete();

    onResult(data);

    final frame = PoseFrame.fromJson(msg);
    interpolator.push(frame.landmarks, at: DateTime.now());
    latest.value = frame;
  }
}
