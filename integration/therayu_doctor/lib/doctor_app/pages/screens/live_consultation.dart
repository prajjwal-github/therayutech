import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:therayu_doctor/ai/ai_call_controller.dart';
import 'package:therayu_doctor/ai/ai_panel.dart';
import 'package:therayu_doctor/ai/ai_theme.dart';
import 'package:therayu_doctor/ai/pose_overlay.dart';
import 'package:therayu_doctor/doctor_app/components/consultation_notes_sheet.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/call_summary.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/live_camera_screen.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/call_api_service.dart';
import 'package:therayu_doctor/services/signaling_service.dart';
import 'package:therayu_doctor/services/webrtc_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/route_observer.dart';

class LiveConsultation extends StatefulWidget {
  final int appointmentId;
  final String meetingId;
  final String wsUrl;
  final String patientName;
  final String patientCondition;
  final DateTime appointmentDateTime;

  const LiveConsultation({
    super.key,
    required this.appointmentId,
    required this.meetingId,
    required this.wsUrl,
    required this.patientName,
    required this.patientCondition,
    required this.appointmentDateTime,
  });

  @override
  State<LiveConsultation> createState() => _LiveConsultationState();
}

class _LiveConsultationState extends State<LiveConsultation> with RouteAware {
  late final SignalingService _signaling;
  late final WebRTCService _webrtc;

  /// CR4: floating "ongoing call" banner shown while another screen (e.g. the
  /// assessment) is pushed over the call. Without this the call keeps running
  /// but mute / camera / hang-up become unreachable.
  OverlayEntry? _callBanner;

  /// The call's own route, captured so "tap to return" pops back to exactly
  /// this screen rather than guessing at the stack.
  ModalRoute<void>? _callRoute;

  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  late StreamSubscription<MediaStream?> _remoteStreamSub;
  late StreamSubscription<CallState> _callStateSub;

  /// AI analysis of the patient, run by the patient's app and shown here.
  AiCallController? _ai;
  bool _showAiPanel = false;


  Timer? _callTimer;
  Timer? _waitingTimeout;
  int _callDurationSeconds = 0;
  bool _isCameraEnabled = true;
  bool _isMicrophoneEnabled = true;
  bool _showConsultationSheet = false;
  bool _isConnecting = true;
  bool _initialized = false;
  String? _errorMessage;

  static const double _sheetHeight = 180.0;

  String get _formattedDuration {
    final m = (_callDurationSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_callDurationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── CR4: ongoing-call banner ───────────────────────────────────────────────

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is ModalRoute<void>) {
      _callRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  /// Another screen was pushed on top of the call — raise the banner.
  @override
  void didPushNext() => _showCallBanner();

  /// That screen was popped and the call is visible again — drop the banner.
  @override
  void didPopNext() => _removeCallBanner();

  void _showCallBanner() {
    if (_callBanner != null) return;
    final overlay = Navigator.of(context, rootNavigator: true).overlay;
    if (overlay == null) return;

    _callBanner = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(ctx).padding.top + 8,
        left: 12,
        right: 12,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0A3547),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.videocam, color: Color(0xFF3FA5B1), size: 20),
                const SizedBox(width: 10),
                // Tap the label to jump back to the call screen.
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      final target = _callRoute;
                      if (target == null) return;
                      Navigator.of(context, rootNavigator: true)
                          .popUntil((r) => r == target);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Ongoing consultation • $_formattedDuration',
                            style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        const Text('Tap to return to the call',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: Color(0xFFB9C6CD))),
                      ],
                    ),
                  ),
                ),
                // Mic + hang-up stay reachable from anywhere in the app.
                IconButton(
                  tooltip: _isMicrophoneEnabled ? 'Mute' : 'Unmute',
                  icon: Icon(
                    _isMicrophoneEnabled ? Icons.mic : Icons.mic_off,
                    color: _isMicrophoneEnabled ? Colors.white : Colors.red,
                    size: 20,
                  ),
                  onPressed: () {
                    _toggleMicrophone();
                    _callBanner?.markNeedsBuild();
                  },
                ),
                IconButton(
                  tooltip: 'End call',
                  icon: const Icon(Icons.call_end, color: Colors.red, size: 22),
                  onPressed: () {
                    _removeCallBanner();
                    _endCall();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    overlay.insert(_callBanner!);
  }

  void _removeCallBanner() {
    _callBanner?.remove();
    _callBanner = null;
  }

  @override
  void initState() {
    super.initState();
    _initCall();
  }

  Future<void> _initCall() async {
    try {
      await _remoteRenderer.initialize();

      _signaling = SignalingService();
      _webrtc = WebRTCService(signaling: _signaling, isDoctor: true);

      await _webrtc.initialize();

      _ai = AiCallController(
        poseMessages: _webrtc.aiPoseMessages,
        controlMessages: _webrtc.aiControlMessages,
        channelOpen: _webrtc.aiChannelOpen,
        send: _webrtc.sendAiControl,
        initiallyOpen: _webrtc.isAiChannelOpen,
      );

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
      if (state == CallState.ended) {
        _finishCall();
      } else if (state == CallState.disconnected) {
        setState(() => _errorMessage = 'Connection lost. Please retry.');
      }
    });

      final token = await AuthService.getToken();
      _signaling.connect(widget.wsUrl, widget.meetingId, 'doctor', token: token);

      if (mounted) setState(() => _initialized = true);

      // Auto-end call if patient doesn't join within 60 seconds
      _waitingTimeout = Timer(const Duration(seconds: 60), () {
        if (_isConnecting && mounted) {
          setState(() => _errorMessage = 'Patient did not join. Call ended.');
          _endCall();
        }
      });
    } catch (e) {
      debugPrint('LiveConsultation init error: $e');
      if (mounted) setState(() => _errorMessage = describeCallInitError(e));
    }
  }

  void _startCallTimer() {
    _waitingTimeout?.cancel();
    _callTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callDurationSeconds++);
      // Keep the ongoing-call banner's timer ticking while another screen
      // (e.g. the assessment) is covering the call.
      _callBanner?.markNeedsBuild();
    });
  }

  void _toggleCamera() {
    setState(() => _isCameraEnabled = !_isCameraEnabled);
    _webrtc.toggleCamera(_isCameraEnabled);
  }

  /// Opens or closes the AI panel. Opening it the first time also switches the
  /// AI on; the switch inside the panel turns it off.
  void _toggleAiPanel() {
    final ai = _ai;
    if (ai == null) return;
    setState(() => _showAiPanel = !_showAiPanel);
    if (_showAiPanel && !ai.enabled) ai.setEnabled(true);
  }

  void _toggleMicrophone() {
    setState(() => _isMicrophoneEnabled = !_isMicrophoneEnabled);
    _webrtc.toggleMicrophone(_isMicrophoneEnabled);
  }

  void _endCall() {
    _webrtc.endCall();
    _finishCall();
  }

  void _finishCall() {
    _callTimer?.cancel();
    final duration = _callDurationSeconds;
    // Persist call duration to backend (fire-and-forget)
    CallApiService.endCall(widget.appointmentId, durationSeconds: duration)
        .catchError((_) {});
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CallSummary(
            callDurationSeconds: duration,
            patientName: widget.patientName,
            appointmentDateTime: widget.appointmentDateTime,
            appointmentId: widget.appointmentId,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    // CR4: drop the banner and stop observing routes before tearing the call down.
    appRouteObserver.unsubscribe(this);
    _removeCallBanner();
    _callTimer?.cancel();
    _waitingTimeout?.cancel();
    _ai?.dispose();
    if (_initialized) {
      _remoteStreamSub.cancel();
      _callStateSub.cancel();
      _signaling.dispose();
      _webrtc.dispose();
    }
    _remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: _errorMessage != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontFamily: 'Poppins')),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Go Back', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                )
              : const CircularProgressIndicator(color: Color(0xFF3FA5B1)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.patientName,
              style: const TextStyle(
                fontSize: 20.0,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                color: Color(0xfb3FA5B1),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.patientCondition,
              style: const TextStyle(
                fontSize: 12.0,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                color: Color(primaryColor),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Color(primaryColor)),
                const SizedBox(width: 4),
                Text(
                  _formattedDuration,
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    color: Color(primaryColor),
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, box) {
        final ai = _ai;
        final callView = _buildCallView(context);
        if (!_showAiPanel || ai == null) return callView;

        // Wide screens (web, tablets): panel on the right. Phones: panel
        // below the video, so the controls stay on top of the video.
        final wide = box.maxWidth >= 900;
        final panel = Container(
          color: AiPalette.surface,
          child: AiPanel(controller: ai),
        );
        return wide
            ? Row(children: [
                Expanded(child: callView),
                SizedBox(width: 380, child: panel),
              ])
            : Column(children: [
                Expanded(flex: 3, child: callView),
                Expanded(flex: 2, child: panel),
              ]);
      }),
    );
  }

  Widget _buildCallView(BuildContext context) {
    return Builder(builder: (context) {
        final safeBottom = MediaQuery.of(context).padding.bottom;
        final ai = _ai;
        return Stack(
        children: [
          // Remote video (patient)
          Positioned.fill(
            child: _isConnecting
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_errorMessage == null)
                          const CircularProgressIndicator(color: Color(0xfb3FA5B1))
                        else
                          const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage ?? 'Waiting for patient to join...',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontFamily: 'Poppins',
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

          // AI skeleton and joint angles over the patient's video. The
          // patient's app measures the same unmirrored picture the doctor
          // sees, so no flip is needed here.
          if (ai != null && !_isConnecting)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: ai,
                builder: (context, _) => ai.enabled
                    ? PoseOverlay(
                        frame: ai.latest,
                        interpolator: ai.interpolator,
                        cover: true,
                        showBadge: true,
                        showHands: ai.handsOn,
                      )
                    : const SizedBox.shrink(),
              ),
            ),

          // Local video (doctor) — small pip in corner
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            bottom: _showConsultationSheet ? _sheetHeight + safeBottom + 100.0 : safeBottom + 100.0,
            right: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 108,
                height: 156,
                child: LiveCameraScreen(
                  isCameraEnabled: _isCameraEnabled,
                  isMicrophoneEnabled: _isMicrophoneEnabled,
                  localStream: _webrtc.localStream,
                ),
              ),
            ),
          ),

          // Controls bar
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            bottom: _showConsultationSheet ? _sheetHeight + safeBottom + 22.0 : safeBottom + 22.0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 346.0.clamp(0.0, MediaQuery.of(context).size.width - 40),
                height: 79,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      'assets/icons/patient_info_outlined.svg',
                      Colors.white,
                      () => setState(() => _showConsultationSheet = !_showConsultationSheet),
                    ),
                    _buildActionButton(
                      'assets/icons/video_outlined.svg',
                      _isCameraEnabled ? Colors.white : Colors.red,
                      _toggleCamera,
                    ),
                    _buildActionButton(
                      'assets/icons/microphone_outlined.svg',
                      _isMicrophoneEnabled ? Colors.white : Colors.red,
                      _toggleMicrophone,
                    ),
                    _buildAiButton(
                      active: _showAiPanel,
                      onTap: _toggleAiPanel,
                    ),
                    _buildActionButton(
                      'assets/icons/hang_up_outlined.svg',
                      Colors.white,
                      _endCall,
                      bgColor: Colors.red,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Consultation notes sheet
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            bottom: _showConsultationSheet ? safeBottom : -_sheetHeight - 10,
            left: 0,
            right: 0,
            child: ConsultationNotesSheet(
              onClose: () => setState(() => _showConsultationSheet = false),
              appointmentId: widget.appointmentId,
              patientName: widget.patientName,
            ),
          ),
        ],
        );
      });
  }
}

/// Opens the AI panel; teal while it is open.
Widget _buildAiButton({required bool active, required VoidCallback onTap}) {
  return Tooltip(
    message: 'AI body analysis',
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF3FA5B1) : const Color(0xCC2B2B2B),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.accessibility_new, color: Colors.white, size: 24),
      ),
    ),
  );
}

Widget _buildActionButton(
  String svgPath,
  Color iconColor,
  VoidCallback onTap, {
  Color bgColor = const Color(0xCC2B2B2B),
}) {
  return InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      width: 54,
      height: 54,
      // Dark circle so the white/red icons are visible (they were white
      // icons on a white circle = invisible).
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      padding: const EdgeInsets.all(16),
      child: SvgPicture.asset(
        svgPath,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      ),
    ),
  );
}
