import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class RescheduleAppointmentDialog extends StatefulWidget {
  final String doctorName;
  final String appointmentDate;
  final String appointmentTime;

  const RescheduleAppointmentDialog({
    super.key,
    required this.doctorName,
    required this.appointmentDate,
    required this.appointmentTime,
  });

  @override
  State<RescheduleAppointmentDialog> createState() =>
      _RescheduleAppointmentDialogState();
}

class _RescheduleAppointmentDialogState extends State<RescheduleAppointmentDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, 50 * (1 - _animation.value)),
            child: Opacity(
              opacity: _animation.value,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar
                    Container(
                      width: 64,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC3C3C3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    // Title
                    const Text(
                      'Reschedule Appointment?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: "PoppinsRegular",
                        color: Color(primaryColor),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtitle
                    Text(
                      'Are you sure you want to reschedule this appointment with ${widget.doctorName} on ${widget.appointmentDate} at ${widget.appointmentTime}?',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF939393),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Reason input field
                    TextField(
                      controller: _reasonController,
                      decoration: InputDecoration(
                        hintText: 'Reason for rescheduling (optional)',
                        hintStyle: const TextStyle(
                          color: Color(0xFF939393),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.32,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(secondaryColor),
                            width: 1,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.32,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Cancel Appointment Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pop({
                            'rescheduled': true,
                            'reason': _reasonController.text,
                          });
                        },
                        style: FilledButton.styleFrom(
                          foregroundColor: const Color(0xFFFFFFFF),
                          backgroundColor: const Color(0xFF939393),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          minimumSize: const Size(0, 50),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Reschedule Appointment',
                          style: TextStyle(
                            fontFamily: "PoppinsRegular",
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            letterSpacing: -0.32,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}