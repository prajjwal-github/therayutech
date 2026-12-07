import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:therayu_doctor/ai/ai_channel.dart';
import 'package:therayu_doctor/utils/constants.dart';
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
  final bool isDoctor;

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  final _remoteStreamController = StreamController<MediaStream?>.broadcast();
  final _callStateController = StreamController<CallState>.broadcast();

  Stream<MediaStream?> get remoteStream => _remoteStreamController.stream;
  Stream<CallState> get callState => _callStateController.stream;

  MediaStream? get localStream => _localStream;

  // AI data channels (see lib/ai/ai_channel.dart). The doctor creates them
  // before the offer so they are part of the first negotiation.
  RTCDataChannel? _aiPoseChannel;
  RTCDataChannel? _aiControlChannel;
  final _aiPoseController = StreamController<String>.broadcast();
  final _aiControlController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _aiChannelOpenController = StreamController<bool>.broadcast();

  /// Raw pose results from the patient's AI stream.
  Stream<String> get aiPoseMessages => _aiPoseController.stream;

  /// Status and AI-server messages from the patient app.
  Stream<Map<String, dynamic>> get aiControlMessages =>
      _aiControlController.stream;

  /// True once the patient's app can receive AI commands.
  Stream<bool> get aiChannelOpen => _aiChannelOpenController.stream;
  bool get isAiChannelOpen =>
      _aiControlChannel?.state == RTCDataChannelState.RTCDataChannelOpen;

  /// Sends a command to the patient app's AI stream.
  bool sendAiControl(Map<String, dynamic> msg) {
    final ch = _aiControlChannel;
    if (ch == null || ch.state != RTCDataChannelState.RTCDataChannelOpen) {
      return false;
    }
    try {
      ch.send(RTCDataChannelMessage(jsonEncode(msg)));
      return true;
    } catch (e) {
      debugPrint('[AI] control send failed: $e');
      return false;
    }
  }

  WebRTCService({required SignalingService signaling, required this.isDoctor})
      : _signaling = signaling;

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

    _localStream!.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    await _createAiChannels();

    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams[0];
        _remoteStreamController.add(_remoteStream);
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

  Future<void> _createAiChannels() async {
    if (!isDoctor) return;
    try {
      // Unordered with no retransmits: a late pose result is worthless, so
      // the newest one is never held back waiting for an older one.
      final pose = await _peerConnection!.createDataChannel(
        AiChannel.poseLabel,
        RTCDataChannelInit()
          ..ordered = false
          ..maxRetransmits = 0,
      );
      pose.onMessage = (message) {
        if (!message.isBinary && !_aiPoseController.isClosed) {
          _aiPoseController.add(message.text);
        }
      };
      _aiPoseChannel = pose;

      final control = await _peerConnection!.createDataChannel(
        AiChannel.controlLabel,
        RTCDataChannelInit()..ordered = true,
      );
      control.onMessage = (message) {
        if (message.isBinary) return;
        try {
          final msg = jsonDecode(message.text);
          if (msg is Map<String, dynamic> && !_aiControlController.isClosed) {
            _aiControlController.add(msg);
          }
        } catch (_) {}
      };
      control.onDataChannelState = (state) {
        if (_aiChannelOpenController.isClosed) return;
        _aiChannelOpenController
            .add(state == RTCDataChannelState.RTCDataChannelOpen);
      };
      _aiControlChannel = control;
    } catch (e) {
      // The call must work even if data channels are unavailable.
      debugPrint('[AI] could not create data channels: $e');
    }
  }

  void _listenToSignals() {
    _signaling.messages.listen((msg) async {
      switch (msg.type) {
        case SignalType.peerJoined:
          // Doctor initiates the offer once both peers are in the room
          if (isDoctor) await _createOffer();
          break;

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

  Future<void> _createOffer() async {
    final offer = await _peerConnection!.createOffer(_sdpConstraints);
    await _peerConnection!.setLocalDescription(offer);
    _signaling.sendOffer(offer.toMap());
  }

  Future<void> _handleOffer(Map<String, dynamic> data) async {
    final sdpMap = jsonDecode(data['sdp'] as String) as Map<String, dynamic>;
    final offer = RTCSessionDescription(sdpMap['sdp'] as String, sdpMap['type'] as String);
    await _peerConnection!.setRemoteDescription(offer);
    final answer = await _peerConnection!.createAnswer(_sdpConstraints);
    await _peerConnection!.setLocalDescription(answer);
    _signaling.sendAnswer(answer.toMap());
  }

  Future<void> _handleAnswer(Map<String, dynamic> data) async {
    final sdpMap = jsonDecode(data['sdp'] as String) as Map<String, dynamic>;
    final answer = RTCSessionDescription(sdpMap['sdp'] as String, sdpMap['type'] as String);
    await _peerConnection!.setRemoteDescription(answer);
  }

  Future<void> _handleIceCandidate(Map<String, dynamic> data) async {
    final candidateMap = jsonDecode(data['candidate'] as String) as Map<String, dynamic>;
    final candidate = RTCIceCandidate(
      candidateMap['candidate'] as String,
      candidateMap['sdpMid'] as String?,
      candidateMap['sdpMLineIndex'] as int?,
    );
    await _peerConnection!.addCandidate(candidate);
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
    _aiPoseController.close();
    _aiControlController.close();
    _aiChannelOpenController.close();
    _localStream?.dispose();
    _peerConnection?.close();
    _remoteStreamController.close();
    _callStateController.close();
  }
}

enum CallState { connecting, connected, disconnected, ended }
