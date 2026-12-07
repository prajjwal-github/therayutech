import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/ai/ai_channel.dart';
import 'package:therayu_user/ai/ai_stream_service.dart';
import 'package:therayu_user/ai/guide_banner.dart';
import 'package:therayu_user/ai/pose_frame.dart';
import 'package:therayu_user/ai/pose_overlay.dart';
import 'package:therayu_user/ai/voice_guide.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/signaling_service.dart';
import 'package:therayu_user/services/webrtc_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/constants.dart';

class VideoCallScreen extends StatefulWidget {
  final String meetingId;
  final String wsUrl;
  final String doctorName;
  final int? appointmentId;

  const VideoCallScreen({
    super.key,
    required this.meetingId,
    required this.wsUrl,
    required this.doctorName,
    this.appointmentId,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  late final SignalingService _signaling;
  late final WebRTCService _webrtc;

  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();

  StreamSubscription<MediaStream?>? _remoteStreamSub;
  StreamSubscription<CallState>? _callStateSub;

  // AI analysis: switched on and off by the doctor during the call. The
  // patient only sees the skeleton and joint angles on their own self-view.
  AiStreamService? _ai;
  StreamSubscription<Map<String, dynamic>>? _aiControlSub;
  AiState _aiState = AiState.off;
  bool _selfViewLarge = false;

  // Voice guide: speaks the AI's positioning instructions to the patient while
  // AI analysis is running. Controlled by the doctor over "ai-ctl".
  VoiceGuide? _guide;

  Timer? _callTimer;
  int _callDurationSeconds = 0;
  bool _isCameraEnabled = true;
  bool _isMicrophoneEnabled = true;
  bool _isConnecting = true;
  bool _initialized = false;
  String? _initError;

  String get _formattedDuration {
    final m = (_callDurationSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_callDurationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void initState() {
    super.initState();
    _initCall();
  }

  Future<void> _initCall() async {
    try {
      await _remoteRenderer.initialize();
      await _localRenderer.initialize();

      _signaling = SignalingService();
      _webrtc = WebRTCService(signaling: _signaling);

      await _webrtc.initialize();

      if (_webrtc.localStream != null) {
        _localRenderer.srcObject = _webrtc.localStream;
      }

      _remoteStreamSub = _webrtc.remoteStream.listen((stream) {
        if (stream != null && mounted) {
          setState(() {
            _remoteRenderer.srcObject = stream;
            _isConnecting = false;
          });
          _startCallTimer();
        }
      });

      _callStateSub = _webrtc.callState.listen((state) {
        if (!mounted) return;
        if (state == CallState.ended || state == CallState.disconnected) {
          _finishCall();
        }
      });

      const storage = FlutterSecureStorage();
      _ai = AiStreamService(
        serverUrl: AppConstant.aiWsUrl,
        tokenProvider: () => storage.read(key: 'accessToken'),
        onResult: _webrtc.sendAiPose,
        onServerMessage: (msg) =>
            _webrtc.sendAiControl(<String, dynamic>{'t': 'server', 'msg': msg}),
        onState: _onAiState,
      );
      final guide = VoiceGuide(remoteAudioLevel: _webrtc.remoteAudioLevel);
      _guide = guide;
      final ai = _ai!;
      ai.latest.addListener(() => guide.onFrame(ai.latest.value));
      _aiControlSub = _webrtc.aiControlMessages.listen(_onAiControl);

      final token = await storage.read(key: 'accessToken');
      _signaling.connect(widget.wsUrl, widget.meetingId, 'patient', token: token);

      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) setState(() => _initError = describeCallInitError(e));
    }
  }

  void _onAiControl(Map<String, dynamic> msg) {
    final ai = _ai;
    final stream = _webrtc.localStream;
    if (ai == null) return;
    switch (msg['t']) {
      case 'ai_start':
        if (stream != null) {
          ai.start(stream, mode: msg['mode'] as String?);
        }
        break;
      case 'ai_stop':
        ai.stop();
        break;
      case 'server':
        final inner = msg['msg'];
        if (inner is Map<String, dynamic>) ai.sendControl(inner);
        break;
      case 'guide':
        final on = msg['on'];
        _guide?.applySettings(on: on is bool ? on : null, alert: msg['alert']);
        break;
      case 'guide_now':
        _guide?.guideNow();
        break;
    }
  }

  void _onAiState(AiState state, String? detail) {
    if (_disposed) return;
    _webrtc.sendAiControl(<String, dynamic>{
      't': 'ai_status',
      'state': state.name,
      'detail': ?detail,
    });
    if (state == AiState.running) {
      _guide?.start();
    } else if (state == AiState.off || state == AiState.failed) {
      _guide?.stop();
    }
    if (mounted) setState(() => _aiState = state);
  }

  bool _disposed = false;

  void _startCallTimer() {
    _callTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callDurationSeconds++);
    });
  }

  void _toggleCamera() {
    setState(() => _isCameraEnabled = !_isCameraEnabled);
    _webrtc.toggleCamera(_isCameraEnabled);
  }

  void _toggleMicrophone() {
    setState(() => _isMicrophoneEnabled = !_isMicrophoneEnabled);
    _webrtc.toggleMicrophone(_isMicrophoneEnabled);
  }

  void _endCall() {
    _webrtc.endCall();
    _finishCall();
  }

  Future<void> _finishCall() async {
    if (!mounted) return;
    final apptId = widget.appointmentId;
    if (apptId != null) {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _ReviewSheet(
          doctorName: widget.doctorName,
          appointmentId: apptId,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _disposed = true;
    _callTimer?.cancel();
    _aiControlSub?.cancel();
    _guide?.dispose();
    _ai?.dispose();
    if (_initialized) {
      _remoteStreamSub?.cancel();
      _callStateSub?.cancel();
      _signaling.dispose();
      _webrtc.dispose();
    }
    _remoteRenderer.dispose();
    _localRenderer.dispose();
    super.dispose();
  }

  Widget _buildSelfView(BuildContext context) {
    final aiOn = _aiState != AiState.off;
    final screenWidth = MediaQuery.of(context).size.width;
    final width = !aiOn
        ? 100.0
        : (_selfViewLarge ? (screenWidth * 0.6).clamp(150.0, 420.0) : 150.0);
    final height = aiOn ? width * 4 / 3 : 140.0;
    final ai = _ai;

    return GestureDetector(
      onTap: aiOn ? () => setState(() => _selfViewLarge = !_selfViewLarge) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: width,
              height: height,
              child: _isCameraEnabled
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        RTCVideoView(
                          _localRenderer,
                          mirror: true,
                          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                        ),
                        if (aiOn && ai != null)
                          ValueListenableBuilder<PoseFrame?>(
                            valueListenable: ai.latest,
                            builder: (context, frame, _) => PoseOverlay(
                              frame: frame,
                              interpolator: ai.interpolator,
                              cover: true,
                              mirrorX: true,
                            ),
                          ),
                      ],
                    )
                  : Container(
                      color: Colors.black,
                      child: const Center(
                        child: Icon(Icons.videocam_off, color: Colors.white),
                      ),
                    ),
            ),
          ),
          if (aiOn) ...[
            const SizedBox(height: 6),
            _AiPill(state: _aiState),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_outlined, color: Colors.grey, size: 48),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_initError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70)),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Go Back', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Color(0xFF3FA5B1))),
      );
    }

    // The guide speaks and shows text in the app language (en / hi / mr).
    _guide?.setLanguage(Localizations.localeOf(context).languageCode);
    final guide = _guide;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Remote video (doctor) — fullscreen
            Positioned.fill(
              child: _isConnecting
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(
                            color: Color(0xFF3FA5B1),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Connecting to Dr. ${widget.doctorName}...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'Poppins',
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RTCVideoView(
                      _remoteRenderer,
                      objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                    ),
            ),

            // Doctor name + timer top bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${widget.doctorName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        const Text(
                          'Video Consultation',
                          style: TextStyle(
                            color: Color(0xFF3FA5B1),
                            fontFamily: 'Poppins',
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (!_isConnecting) ...[
                      const Icon(Icons.access_time, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _formattedDuration,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Poppins',
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Local video PiP (patient — top right). While the doctor has AI
            // analysis on, it grows so the skeleton and angles are readable,
            // and a tap makes it larger still.
            Positioned(
              top: 80,
              right: 16,
              child: _buildSelfView(context),
            ),

            // Voice guide banner — the positioning instruction in large text,
            // just above the controls, while the doctor has AI analysis on.
            if (guide != null && _aiState != AiState.off)
              Positioned(
                left: 16,
                right: 16,
                bottom: 116,
                child: ListenableBuilder(
                  listenable: guide,
                  builder: (context, _) {
                    final phrase = guide.phrase;
                    if (phrase == null) return const SizedBox.shrink();
                    return GuideBanner(phrase: phrase, language: guide.language);
                  },
                ),
              ),

            // Controls bar — bottom
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 280.0.clamp(0.0, MediaQuery.of(context).size.width - 40),
                  height: 76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ControlButton(
                        icon: _isMicrophoneEnabled ? Icons.mic : Icons.mic_off,
                        color: Colors.white,
                        backgroundColor: _isMicrophoneEnabled
                            ? Colors.white.withValues(alpha: 0.25)
                            : Colors.red,
                        onTap: _toggleMicrophone,
                      ),
                      _ControlButton(
                        icon: _isCameraEnabled ? Icons.videocam : Icons.videocam_off,
                        color: Colors.white,
                        backgroundColor: _isCameraEnabled
                            ? Colors.white.withValues(alpha: 0.25)
                            : Colors.red,
                        onTap: _toggleCamera,
                      ),
                      _ControlButton(
                        icon: Icons.call_end,
                        color: Colors.white,
                        backgroundColor: Colors.red,
                        onTap: _endCall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.backgroundColor = const Color(0x40FFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  final String doctorName;
  final int appointmentId;

  const _ReviewSheet({required this.doctorName, required this.appointmentId});

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  double _rating = 0;
  final _commentCtrl = TextEditingController();
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await AppointmentService().submitReview(
        appointmentId: widget.appointmentId,
        rating: _rating,
        comment: _commentCtrl.text.trim(),
      );
      if (mounted) setState(() => _submitted = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't submit review. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: _submitted ? _buildThanks() : _buildForm(),
    );
  }

  Widget _buildThanks() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 64,
          width: 64,
          decoration: BoxDecoration(
            color: const Color(secondaryColor).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle, color: Color(secondaryColor), size: 40),
        ),
        const SizedBox(height: 16),
        const Text(
          'Thank you for your feedback!',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Rate Dr. ${widget.doctorName}',
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              color: Colors.grey,
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'How was your consultation?',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (i) {
            final star = i + 1;
            return GestureDetector(
              onTap: () => setState(() => _rating = star.toDouble()),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  star <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: star <= _rating ? const Color(0xFFFFC107) : Colors.grey.shade400,
                  size: 40,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _commentCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Share your experience (optional)',
            hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(secondaryColor)),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor),
              disabledBackgroundColor: const Color(secondaryColor).withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    'Submit Review',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Small label under the self-view so the patient knows the doctor has AI
/// analysis running.
class _AiPill extends StatelessWidget {
  const _AiPill({required this.state});

  final AiState state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      AiState.running => ('AI analysis on', const Color(0xFF4FD1A5)),
      AiState.connecting => ('AI starting…', const Color(0xFFD9A32B)),
      AiState.reconnecting => ('AI reconnecting…', const Color(0xFFD9A32B)),
      AiState.failed => ('AI unavailable', const Color(0xFFE2664C)),
      AiState.off => ('', Colors.transparent),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
