import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class LiveCameraScreen extends StatefulWidget {
  final bool isCameraEnabled;
  final bool isMicrophoneEnabled;
  // When provided, uses this stream instead of opening a new one.
  // Pass the stream from WebRTCService so tracks stay in sync with the peer connection.
  final MediaStream? localStream;

  const LiveCameraScreen({
    super.key,
    required this.isCameraEnabled,
    required this.isMicrophoneEnabled,
    this.localStream,
  });

  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  MediaStream? _ownedStream; // only set when we created the stream ourselves
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeRenderer();
  }

  Future<void> _initializeRenderer() async {
    try {
      await _localRenderer.initialize();

      if (widget.localStream != null) {
        _localRenderer.srcObject = widget.localStream;
        setState(() => _isInitialized = true);
      } else {
        await _getUserMedia();
      }
    } catch (e) {
      setState(() => _errorMessage = _friendlyError(e.toString()));
    }
  }

  @override
  void didUpdateWidget(LiveCameraScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If an external stream was just provided, attach it
    if (widget.localStream != null && oldWidget.localStream != widget.localStream) {
      _localRenderer.srcObject = widget.localStream;
      setState(() => _isInitialized = true);
      return;
    }

    // When using an external stream, toggle track enabled state directly
    if (widget.localStream != null) {
      if (oldWidget.isCameraEnabled != widget.isCameraEnabled) {
        widget.localStream!.getVideoTracks().forEach((t) => t.enabled = widget.isCameraEnabled);
      }
      if (oldWidget.isMicrophoneEnabled != widget.isMicrophoneEnabled) {
        widget.localStream!.getAudioTracks().forEach((t) => t.enabled = widget.isMicrophoneEnabled);
      }
      return;
    }

    // Owned stream: recreate or toggle as before
    if (oldWidget.isCameraEnabled != widget.isCameraEnabled) _handleCameraToggle();
    if (oldWidget.isMicrophoneEnabled != widget.isMicrophoneEnabled) _handleMicrophoneToggle();
  }

  Future<void> _getUserMedia() async {
    try {
      _ownedStream = await navigator.mediaDevices.getUserMedia({
        'audio': widget.isMicrophoneEnabled,
        'video': widget.isCameraEnabled
            ? {'facingMode': 'user', 'width': 640, 'height': 480}
            : false,
      });
      _localRenderer.srcObject = _ownedStream;
      setState(() {
        _isInitialized = true;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = _friendlyError(e.toString());
        _isInitialized = false;
      });
    }
  }

  Future<void> _handleCameraToggle() async {
    if (_ownedStream == null) return;
    final videoTracks = _ownedStream!.getVideoTracks();
    if (widget.isCameraEnabled && videoTracks.isEmpty) {
      _ownedStream?.dispose();
      await _getUserMedia();
    } else {
      for (final t in videoTracks) { t.enabled = widget.isCameraEnabled; }
      setState(() {});
    }
  }

  Future<void> _handleMicrophoneToggle() async {
    if (_ownedStream == null) return;
    final audioTracks = _ownedStream!.getAudioTracks();
    if (widget.isMicrophoneEnabled && audioTracks.isEmpty) {
      _ownedStream?.dispose();
      await _getUserMedia();
    } else {
      for (final t in audioTracks) { t.enabled = widget.isMicrophoneEnabled; }
      setState(() {});
    }
  }

  String _friendlyError(String error) {
    if (error.contains('NotAllowedError') || error.contains('PermissionDeniedError')) {
      return 'Camera/microphone permission denied. Please allow access and try again.';
    } else if (error.contains('NotFoundError')) {
      return 'No camera or microphone found on this device.';
    } else if (error.contains('NotReadableError')) {
      return 'Camera/microphone is already in use by another application.';
    }
    return 'Camera/microphone unavailable. Please check permissions.';
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _ownedStream?.dispose(); // only dispose stream we created ourselves
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off, color: Colors.white54, size: 28),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ),
              ElevatedButton(onPressed: _getUserMedia, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (!widget.isCameraEnabled) {
      return Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Center(child: Icon(Icons.videocam_off, color: Colors.white, size: 22)),
            if (!widget.isMicrophoneEnabled)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.mic_off, color: Colors.white, size: 22),
              ),
          ],
        ),
      );
    }

    return SizedBox.expand(
      child: _isInitialized
          ? Stack(
              fit: StackFit.expand,
              children: [
                RTCVideoView(
                  _localRenderer,
                  mirror: true,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
                if (!widget.isMicrophoneEnabled)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(Icons.mic_off, color: Colors.white, size: 22),
                  ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
