import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/models/user_profile/doctor_diagnosis_model.dart';
import 'package:therayu_user/screens/user_profile_main_screen_components/user_profile_doctor_diagnosis_screen.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Read-only details for a completed appointment, opened from the patient's
/// Schedule → History. Shows the appointment info plus the consultation
/// summary (doctor's assessment + prescription) for the visit.
class AppointmentDetailsScreen extends StatefulWidget {
  final String doctorName;
  final DateTime scheduledAt;
  final String mode;
  final String status;

  const AppointmentDetailsScreen({
    super.key,
    required this.doctorName,
    required this.scheduledAt,
    required this.mode,
    required this.status,
  });

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final _api = ApiService();
  bool _loading = true;
  DoctorDiagnosisModel? _diagnosis;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final userId = await AppointmentService().getUserId();
      // Fetch the diagnosis AND the treatment plan so the details show probable
      // cause + prescribed medicines, not just the bare condition.
      final results = await Future.wait([
        _api.getDiagnosis(userId).catchError((_) => <Map<String, dynamic>>[]),
        _api
            .getTreatmentPlan(userId)
            .catchError((_) => <String, dynamic>{}),
      ]);
      final list = (results[0] as List).cast<Map<String, dynamic>>();
      final planRaw = results[1] as Map<String, dynamic>;
      _diagnosis = _mapDiagnosis(list, planRaw);
    } catch (_) {
      _diagnosis = null;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Mirrors the profile bloc: pick the first appointment that actually carries
  // a diagnosis so we don't render blank rows, and enrich it with probable
  // cause + the plan's prescribed medicines.
  DoctorDiagnosisModel? _mapDiagnosis(
      List<Map<String, dynamic>> list, Map<String, dynamic> planRaw) {
    if (list.isEmpty) return null;
    bool has(Map<String, dynamic> e) =>
        ((e['condition'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['affectedArea'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['severity'] as String?)?.trim().isNotEmpty ?? false) ||
        ((e['duration'] as int?) ?? 0) > 0;
    final d = list.firstWhere(has, orElse: () => <String, dynamic>{});
    if (d.isEmpty) return null;
    final meds = (planRaw['medicines'] as List? ?? []).map((m) {
      final freq = (m['frequency'] ?? '').toString();
      final xTimes =
          int.tryParse(RegExp(r'\d+').firstMatch(freq)?.group(0) ?? '') ?? 0;
      return MedicineModel(
        name: (m['name'] ?? '').toString(),
        xTimes: xTimes,
        xDays: (m['durationDays'] as int?) ?? 0,
        dosage: (m['dosage'] ?? '').toString(),
        frequencyText: freq,
      );
    }).toList();
    return DoctorDiagnosisModel(
      doctor: DoctorWithIdNameModel(
        id: '',
        doctorName: d['doctorName'] as String? ?? widget.doctorName,
        speciality: d['doctorSpeciality'] as String? ?? '',
        profileUrl: '',
      ),
      diagnosisSummary: DiagnosisSummaryModel(
        condition: d['condition'] as String? ?? '',
        affectedArea: d['affectedArea'] as String? ?? '',
        severity: d['severity'] as String? ?? '',
        duration: d['duration'] as int? ?? 0,
        probableCause: d['probableCause'] as String? ?? '',
      ),
      prescribedMedicines: meds,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Appointment Details',
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w600,
                color: Color(primaryColor),
                fontSize: 18)),
      ),
      body: Column(
        children: [
          _infoCard(),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(secondaryColor)))
                : UserProfileDoctorDiagnosisScreen(
                    isLoading: false,
                    doctorDiagnosis: _diagnosis,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: const Color(primaryColor).withAlpha(20),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.doctorName,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(primaryColor))),
          const SizedBox(height: 8),
          _row(Icons.calendar_today_outlined,
              DateFormat('dd MMMM yyyy · hh:mm a').format(widget.scheduledAt)),
          const SizedBox(height: 4),
          _row(Icons.videocam_outlined, widget.mode),
          const SizedBox(height: 4),
          _row(Icons.check_circle_outline, widget.status),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(secondaryColor)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  color: Color(0xFF5A5A5A))),
        ),
      ],
    );
  }
}
