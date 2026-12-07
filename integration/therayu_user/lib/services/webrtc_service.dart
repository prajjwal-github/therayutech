import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:therayu_user/ai/ai_channel.dart';
import 'package:therayu_user/utils/constants.dart';
import 'signaling_service.dart';

final _iceServers = {
  'iceServers': [
    {'urls': 'stun:stun.l.google.com:19302'},
    {'urls': 'stun:stun1.l.google.com:19302'},
    {
      'urls': AppConstant.turnServerUrl,
      'username': AppConstant.turnUsername,
      'credential': AppConstant.turnCredential,
    },
  ],
  // Pre-gather ICE candidates so connection setup is faster, and use the
  // modern unified-plan SDP semantics.
  'iceCandidatePoolSize': 2,
  'sdpSemantics': 'unified-plan',
};

const _sdpConstraints = {
  'mandatory': {'OfferToReceiveAudio': true, 'OfferToReceiveVideo': true},
  'optional': [],
};

enum CallState { connecting, connected, disconnected, ended }

/// getUserMedia failures are the usual reason a call fails to start — name
/// the specific cause instead of a generic "check your connection", and keep
/// the raw error visible for anything unrecognized.
String describeCallInitError(Object e) {
  final s = e.toString();
  if (s.contains('NotAllowedError') || s.contains('PermissionDenied')) {
    return 'Camera & microphone access was denied.\nPlease allow access in your browser or app settings, then try again.';
  }
  if (s.contains('NotReadableError') || s.contains('TrackStartError')) {
    return 'The camera is already in use by another app or browser window.\nClose it and try again.';
  }
  if (s.contains('NotFoundError') || s.contains('DevicesNotFoundError')) {
    return 'No camera or microphone was found on this device.';
  }
  return "Couldn't start the call.\n$s";
}

class WebRTCService {
  final SignalingService _signaling;

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  final _remoteStreamController = StreamController<MediaStream?>.broadcast();
  final _callStateController = StreamController<CallState>.broadcast();

  Stream<MediaStream?> get remoteStream => _remoteStreamController.stream;
  Stream<CallState> get callState => _callStateController.stream;
  MediaStream? get localStream => _localStream;

  // AI data channels, opened by the doctor app (see lib/ai/ai_channel.dart).
  RTCDataChannel? _aiPoseChannel;
  RTCDataChannel? _aiControlChannel;
  final _aiControlController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Control messages from the doctor's AI panel (start, stop, settings).
  Stream<Map<String, dynamic>> get aiControlMessages =>
      _aiControlController.stream;

  /// Sends one AI pose result to the doctor. Dropped silently if the channel
  /// is not open: the next result replaces it anyway.
  void sendAiPose(String json) {
    final ch = _aiPoseChannel;
    if (ch == null || ch.state != RTCDataChannelState.RTCDataChannelOpen) return;
    // A slow link must not build a queue of stale results.
    if ((ch.bufferedAmount ?? 0) > 64 * 1024) return;
    try {
      ch.send(RTCDataChannelMessage(json));
    } catch (e) {
      debugPrint('[AI] pose send failed: $e');
    }
  }

  /// Sends an AI status or server message to the doctor.
  void sendAiControl(Map<String, dynamic> msg) {
    final ch = _aiControlChannel;
    if (ch == null || ch.state != RTCDataChannelState.RTCDataChannelOpen) return;
    try {
      ch.send(RTCDataChannelMessage(jsonEncode(msg)));
    } catch (e) {
      debugPrint('[AI] control send failed: $e');
    }
  }

  WebRTCService({required SignalingService signaling}) : _signaling = signaling;

  Future<void> initialize() async {
    await _startLocalStream();
    await _createPeerConnection();
    _listenToSignals();
  }

  Future<void> _startLocalStream() async {
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': {'facingMode': 'user', 'width': 640, 'height': 480},
    });
  }

  Future<void> _createPeerConnection() async {
    _peerConnection = await createPeerConnection(_iceServers);

    for (final track in _localStream!.getTracks()) {
      _peerConnection!.addTrack(track, _localStream!);
    }

    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams[0];
        _remoteStreamController.add(_remoteStream);
      }
    };

    _peerConnection!.onDataChannel = (channel) {
      if (channel.label == AiChannel.poseLabel) {
        _aiPoseChannel = channel;
      } else if (channel.label == AiChannel.controlLabel) {
        _aiControlChannel = channel;
        channel.onMessage = (message) {
          if (message.isBinary) return;
          try {
            final msg = jsonDecode(message.text);
            if (msg is Map<String, dynamic> && !_aiControlController.isClosed) {
              _aiControlController.add(msg);
            }
          } catch (_) {}
        };
      }
    };

    _peerConnection!.onIceCandidate = (candidate) {
      _signaling.sendIceCandidate(candidate.toMap());
    };

    _peerConnection!.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        _callStateController.add(CallState.connected);
      } else if (state == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        _callStateController.add(CallState.disconnected);
      }
    };
  }

  void _listenToSignals() {
    _signaling.messages.listen((msg) async {
      switch (msg.type) {
        // Patient is never the one creating the offer — doctor does
        case SignalType.offer:
          await _handleOffer(msg.data);
          break;
        case SignalType.answer:
          await _handleAnswer(msg.data);
          break;
        case SignalType.iceCandidate:
          await _handleIceCandidate(msg.data);
          break;
        case SignalType.endCall:
        case SignalType.peerDisconnected:
          _callStateController.add(CallState.ended);
          break;
        default:
          break;
      }
    });
  }

  Future<void> _handleOffer(Map<String, dynamic> data) async {
    final sdpMap = jsonDecode(data['sdp'] as String) as Map<String, dynamic>;
    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(sdpMap['sdp'] as String, sdpMap['type'] as String),
    );
    final answer = await _peerConnection!.createAnswer(_sdpConstraints);
    await _peerConnection!.setLocalDescription(answer);
    _signaling.sendAnswer(answer.toMap());
  }

  Future<void> _handleAnswer(Map<String, dynamic> data) async {
    final sdpMap = jsonDecode(data['sdp'] as String) as Map<String, dynamic>;
    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(sdpMap['sdp'] as String, sdpMap['type'] as String),
    );
  }

  Future<void> _handleIceCandidate(Map<String, dynamic> data) async {
    final c = jsonDecode(data['candidate'] as String) as Map<String, dynamic>;
    await _peerConnection!.addCandidate(RTCIceCandidate(
      c['candidate'] as String,
      c['sdpMid'] as String?,
      c['sdpMLineIndex'] as int?,
    ));
  }

  /// Loudness (0..1) of the doctor's incoming audio right now, or null when it
  /// cannot be read. The voice guide uses it to stay quiet while the doctor
  /// talks.
  Future<double?> remoteAudioLevel() async {
    final pc = _peerConnection;
    if (pc == null || _disposed) return null;
    final reports = await pc.getStats();
    for (final r in reports) {
      final v = r.values;
      final isAudio = v['kind'] == 'audio' || v['mediaType'] == 'audio';
      final inbound = r.type == 'inbound-rtp' ||
          (r.type == 'track' && v['remoteSource'] == true);
      if (!isAudio || !inbound) continue;
      final level = v['audioLevel'];
      if (level is num) return level.toDouble();
      if (level is String) return double.tryParse(level);
    }
    return null;
  }

  void toggleCamera(bool enabled) {
    _localStream?.getVideoTracks().forEach((t) => t.enabled = enabled);
  }

  void toggleMicrophone(bool enabled) {
    _localStream?.getAudioTracks().forEach((t) => t.enabled = enabled);
  }

  void endCall() {
    _signaling.sendEndCall();
    dispose();
  }

  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _aiPoseChannel?.close();
    _aiControlChannel?.close();
    _aiControlController.close();
    _localStream?.dispose();
    _peerConnection?.close();
    _remoteStreamController.close();
    _callStateController.close();
  }
}
