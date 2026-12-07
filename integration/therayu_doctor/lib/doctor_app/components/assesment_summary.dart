import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';

class AssessmentSummary extends StatelessWidget {
  final PatientProfileModel profile;

  const AssessmentSummary({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final painLabel = profile.painLevel != null
        ? '${profile.painLevel}/10'
        : '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Assessment Summary",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xfb0A3547),
            fontFamily: "Poppins",
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                spreadRadius: 1,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildText("Suspected Diagnosis", profile.chiefComplaints ?? "—"),
              _buildText("Pain Level", painLabel),
              if (profile.painCharacteristics.isNotEmpty) ...[
                const Text(
                  "Pain Characteristics :",
                  style: TextStyle(
                    color: Color(0xfb0A3547),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    fontFamily: 'Poppins',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: profile.painCharacteristics
                        .map((c) => _buildBulletPoint(c))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 5),
              ],
              _buildText(
                  "Functional Limitation", profile.functionalLimitation ?? "—"),
              _buildText(
                  "Special Test Findings", profile.specialTestFindings ?? "—"),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _buildText(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "$label : ",
            style: const TextStyle(
              color: Color(0xfb0A3547),
              fontWeight: FontWeight.w500,
              fontSize: 15,
              fontFamily: 'Poppins',
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              color: Color(0xfb555454),
              fontWeight: FontWeight.w400,
              fontSize: 14,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildBulletPoint(String text) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text("• ", style: TextStyle(fontSize: 16)),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xfb555454),
            fontFamily: 'Poppins',
          ),
        ),
      ),
    ],
  );
}
