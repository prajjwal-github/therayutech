import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/treatment_plan/assign_meditation_screen.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// CR10 — Treatment Plan hub: Exercise, Meditation, Medicine.
///
/// Each sub-module opens its own screen. Exercise and Medicine reuse the
/// existing assign-exercise and prescription flows; Meditation is new and
/// assigns from the existing meditation library.
class TreatmentPlanHub extends StatelessWidget {
  final int appointmentId;
  final int? patientId;

  const TreatmentPlanHub({
    super.key,
    required this.appointmentId,
    this.patientId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('Treatment Plan',
            style: TextStyle(
                color: Color(primaryColor),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // CR8: prescribe vs browse are separate entries.
          _row(
            context,
            icon: Icons.assignment_turned_in_outlined,
            title: 'Assessment Prescribe',
            subtitle: 'Select exercises and assign them to the patient',
            onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
              'assign_exercise',
              arguments: {'appointmentId': appointmentId},
            ),
          ),
          _row(
            context,
            icon: Icons.photo_library_outlined,
            title: 'Exercise Gallery',
            subtitle: 'Browse the exercise library for reference',
            onTap: () => Navigator.of(context, rootNavigator: true)
                .pushNamed('exercise_gallery'),
          ),
          _row(
            context,
            icon: Icons.self_improvement,
            title: 'Meditation',
            subtitle: 'Assign meditation and breathing practices',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    AssignMeditationScreen(appointmentId: appointmentId),
              ),
            ),
          ),
          _row(
            context,
            icon: Icons.medication_outlined,
            title: 'Medicine',
            subtitle: 'Write or update the prescription',
            onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
              'prescription_form',
              arguments: {'appointmentId': appointmentId},
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Icon(icon, color: const Color(0xFF35A5B1)),
        title: Text(title,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Color(primaryColor))),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: Color(0xFF939393))),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF939393)),
        onTap: onTap,
      ),
    );
  }
}
