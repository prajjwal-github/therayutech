import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/medical_history_model.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class MedicalHistory extends StatefulWidget {
  final PatientProfileModel profile;

  const MedicalHistory({super.key, required this.profile});

  @override
  State<MedicalHistory> createState() => _MedicalHistoryState();
}

class _MedicalHistoryState extends State<MedicalHistory> {
  MedicalHistoryModel? _medHistory;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await UserApiService().fetchMedicalHistory(widget.profile.patientId);
    if (mounted) setState(() { _medHistory = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final med = _medHistory;

    final primaryIssue = med?.primaryIssue ?? profile.chiefComplaints ?? '—';
    final associated = med?.associatedCondition ?? profile.otherComplaints ?? '—';
    final surgical = med?.surgicalHistory ?? profile.pastSurgeryName ?? 'None';
    final family = med?.familyDisease ?? profile.familyDisease ?? '—';
    final lifestyle = med?.lifestyleFactors.isNotEmpty == true
        ? med!.lifestyleFactors
        : profile.lifestyleFactors;
    final reports = med?.reports ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Medical History",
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
              _buildText("Primary Issue", primaryIssue),
              _buildText("Associated Condition", associated),
              _buildText("Surgical History", surgical),
              _buildText("Family Disease", family),
              _buildText("Allergies", profile.allergies ?? "None reported"),
              if (lifestyle.isNotEmpty) ...[
                const Text(
                  "Lifestyle Factors :",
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
                    children: lifestyle.map((f) => _buildBulletPoint(f)).toList(),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              // Structured Previous History (Previous History Assessment.docx)
              if (profile.medicalConditions.isNotEmpty ||
                  profile.surgicalProcedures.isNotEmpty ||
                  profile.currentMedications.isNotEmpty ||
                  (profile.additionalMedications?.trim().isNotEmpty ?? false) ||
                  (profile.drugAllergies?.trim().isNotEmpty ?? false)) ...[
                const Text(
                  "Previous History :",
                  style: TextStyle(
                    color: Color(0xfb0A3547),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 4),
                if (profile.medicalConditions.isNotEmpty)
                  _buildText(
                      "Medical${(profile.medicalSince?.trim().isNotEmpty ?? false) ? ' (since ${profile.medicalSince})' : ''}",
                      profile.medicalConditions.join(', ')),
                if (profile.surgicalProcedures.isNotEmpty)
                  _buildText(
                      "Surgical${(profile.surgicalSince?.trim().isNotEmpty ?? false) ? ' (since ${profile.surgicalSince})' : ''}",
                      profile.surgicalProcedures.join(', ')),
                if (profile.currentMedications.isNotEmpty)
                  _buildText(
                      "Current Medications", profile.currentMedications.join(', ')),
                if (profile.additionalMedications?.trim().isNotEmpty ?? false)
                  _buildText(
                      "Additional Medications", profile.additionalMedications!),
                if (profile.drugAllergies?.trim().isNotEmpty ?? false)
                  _buildText("Drug Allergies", profile.drugAllergies!),
                const SizedBox(height: 10),
              ],
              // Previous Reports
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else if (reports.isNotEmpty) ...[
                const Text(
                  "Previous Reports:",
                  style: TextStyle(
                    color: Color(0xfb0A3547),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                ...reports.map((r) => _buildReportCard(r)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(ReportInfo report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          bottom: BorderSide(color: const Color(0xFFE8AC2A), width: 2),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.insert_drive_file_outlined,
              size: 28, color: Color(primaryColor)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              report.reportName,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Color(primaryColor),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (report.documentUrl != null) {
                launchUrl(Uri.parse(report.documentUrl!),
                    mode: LaunchMode.externalApplication);
              }
            },
            child: const Icon(Icons.close, size: 18, color: Color(0xFF888888)),
          ),
        ],
      ),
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
