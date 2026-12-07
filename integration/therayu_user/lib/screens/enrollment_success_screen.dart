import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

/// Route arguments:
///   {'message': String, 'transactionId': String, 'sessionId': int,
///    'sessionTitle': String, 'selectedDate': DateTime?, 'selectedSlot': String?}
class EnrollmentSuccessScreen extends StatelessWidget {
  const EnrollmentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final txnId = args?['transactionId'] as String? ?? '-';
    final sessionTitle = args?['sessionTitle'] as String? ?? 'Yoga Session';
    final selectedDate = args?['selectedDate'] as DateTime?;
    final selectedSlot = args?['selectedSlot'] as String?;

    final dateLabel = selectedDate != null
        ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
        : null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),

              // Animated success circle
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 56,
                  color: Color(0xFF43A047),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Appointment Booked!',
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(primaryColor),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your yoga session has been confirmed.\nSee you on the mat!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  color: Colors.grey.shade500,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),

              // Booking details card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.self_improvement_rounded,
                      label: 'Session',
                      value: sessionTitle,
                    ),
                    if (dateLabel != null) ...[
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Date',
                        value: dateLabel,
                      ),
                    ],
                    if (selectedSlot != null) ...[
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.access_time_rounded,
                        label: 'Time',
                        value: selectedSlot,
                      ),
                    ],
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: Icons.videocam_outlined,
                      label: 'Mode',
                      value: 'Online (Video)',
                    ),
                    const Divider(height: 20),
                    _DetailRow(
                      icon: Icons.receipt_long_outlined,
                      label: 'Txn ID',
                      value: txnId,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Buttons
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, 'yoga_main', (r) => false),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(secondaryColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'View My Courses',
                    style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/', (r) => false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(secondaryColor),
                    side: const BorderSide(color: Color(secondaryColor)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'Go to Home',
                    style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(secondaryColor)),
        const SizedBox(width: 10),
        Text(
          '$label:',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 13,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
            ),
          ),
        ),
      ],
    );
  }
}
