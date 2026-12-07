import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:therayu_user/screens/video_call_screen.dart';
import 'package:therayu_user/services/call_notification_service.dart'
    if (dart.library.html) 'package:therayu_user/services/call_notification_service_stub.dart';

class IncomingCallScreen extends StatefulWidget {
  final String meetingId;
  final String wsUrl;
  final String doctorName;
  final String doctorSpecialty;

  const IncomingCallScreen({
    super.key,
    required this.meetingId,
    required this.wsUrl,
    required this.doctorName,
    required this.doctorSpecialty,
  });

  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  Timer? _ringTimer;
  Timer? _autoDeclineTimer;
  StreamSubscription<void>? _cancelSub;

  @override
  void initState() {
    super.initState();

    _cancelSub = CallNotificationService.callCancelled.listen((_) => _declineCall());

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    HapticFeedback.heavyImpact();
    _ringTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => HapticFeedback.heavyImpact(),
    );

    // Stop ringing if the patient does not answer within 60 seconds.
    _autoDeclineTimer = Timer(const Duration(seconds: 60), _declineCall);
  }

  void _acceptCall() {
    _stopRinging();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => VideoCallScreen(
          meetingId: widget.meetingId,
          wsUrl: widget.wsUrl,
          doctorName: widget.doctorName,
        ),
      ),
    );
  }

  void _declineCall() {
    _stopRinging();
    if (mounted) Navigator.of(context).pop();
  }

  void _stopRinging() {
    _ringTimer?.cancel();
    _autoDeclineTimer?.cancel();
  }

  @override
  void dispose() {
    _cancelSub?.cancel();
    _pulseController.dispose();
    _stopRinging();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A3547),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Text(
              'Incoming Video Call',
              style: TextStyle(
                color: Color(0xFF3FA5B1),
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF3FA5B1).withValues(alpha: 0.2),
                      border: Border.all(
                        color: const Color(0xFF3FA5B1),
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 64,
                      color: Color(0xFF3FA5B1),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Dr. ${widget.doctorName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.doctorSpecialty.isNotEmpty
                  ? widget.doctorSpecialty
                  : 'Video Consultation',
              style: const TextStyle(
                color: Color(0xFF3FA5B1),
                fontFamily: 'Poppins',
                fontSize: 16,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallActionButton(
                    icon: Icons.call_end,
                    label: 'Decline',
                    color: Colors.red,
                    onTap: _declineCall,
                  ),
                  _CallActionButton(
                    icon: Icons.videocam,
                    label: 'Accept',
                    color: Colors.green,
                    onTap: _acceptCall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}

class _CallActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CallActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Poppins',
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
