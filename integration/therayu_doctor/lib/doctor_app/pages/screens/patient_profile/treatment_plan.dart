import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:therayu_doctor/doctor_app/models/clinical_notes_model.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/services/clinical_notes_service.dart';
import 'package:therayu_doctor/services/report/report_pdf_service.dart';
import 'package:therayu_doctor/services/user_api_service.dart';

class TreatmentPlan extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final String patientName;
  final String? treatmentGoal;
  final String? treatmentTimeline;
  final int? patientId;

  const TreatmentPlan({
    super.key,
    required this.appointments,
    required this.patientName,
    this.treatmentGoal,
    this.treatmentTimeline,
    this.patientId,
  });

  @override
  Widget build(BuildContext context) {
    // Latest appointment exercises for the exercise analysis card
    final latestExercises = appointments.isNotEmpty
        ? appointments.last.exercises
        : <ExerciseDetailModel>[];

    return SingleChildScrollView(
      child: Container(
      color: const Color.fromARGB(255, 245, 247, 247),
      padding: const EdgeInsets.only(right: 20, left: 20, top: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise & Treatment Analysis section
          if (treatmentGoal != null || latestExercises.isNotEmpty) ...[
            const Text(
              "Exercise & Treatment Analysis",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',
                letterSpacing: 0.5,
                color: Color(0XFF0A3547),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 4),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (treatmentGoal != null) ...[
                    _infoRow("Phase 1 Goal", treatmentGoal!),
                    const Divider(height: 16, color: Color(0xFFEEEEEE)),
                  ],
                  if (treatmentTimeline != null) ...[
                    _infoRow("Timeline", treatmentTimeline!),
                    const Divider(height: 16, color: Color(0xFFEEEEEE)),
                  ],
                  if (latestExercises.isNotEmpty) ...[
                    Row(
                      children: [
                        const Text(
                          "Exercises Allotted :",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(0XFF0A3547),
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: appointments.isEmpty
                              ? null
                              : () => Navigator.of(context, rootNavigator: true)
                                  .pushNamed('assign_exercise', arguments: {
                                    'appointmentId':
                                        appointments.last.appointmentId,
                                  }),
                          child: const Icon(Icons.edit_outlined,
                              size: 20, color: Color(0XFFE8AC2A)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...latestExercises.map((ex) => _buildExerciseCard(ex)),
                  ],
                  if (patientId != null) _buildMeditationsSection(),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          const Text(
            "Past Sessions",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
              letterSpacing: 1,
              color: Color(0XFF0A3547),
            ),
          ),
          const SizedBox(height: 8),
          if (appointments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "No sessions recorded yet",
                  style: TextStyle(
                    color: Colors.grey,
                    fontFamily: "Poppins",
                  ),
                ),
              ),
            )
          else
            MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListView.builder(
                itemCount: appointments.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final appt = appointments[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    margin: const EdgeInsets.only(bottom: 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Date column
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              appt.monthLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                fontFamily: 'Poppins',
                                letterSpacing: 1,
                                color: Color(0XFF5A5A5A),
                              ),
                            ),
                            Text(
                              appt.dayLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                fontFamily: 'Poppins',
                                letterSpacing: 1,
                                color: Color(0XFF0A3547),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Container(
                          margin:
                              const EdgeInsets.only(top: 10, bottom: 8.6),
                          width: 3,
                          height: 36.4,
                          color: const Color(0XFFD9D9D9),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // Name the visit after the routine/assessment
                                    // instead of an anonymous "Session N".
                                    Text(
                                      (appt.planName?.trim().isNotEmpty ?? false)
                                          ? appt.planName!.trim()
                                          : (appt.assessmentType
                                                      ?.trim()
                                                      .isNotEmpty ??
                                                  false)
                                              ? appt.assessmentType!.trim()
                                              : 'Session ${index + 1}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        color: const Color(0XFF0A3547),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    if ((appt.assessmentType?.trim().isNotEmpty ??
                                            false) &&
                                        (appt.planName?.trim().isNotEmpty ??
                                            false))
                                      Text(
                                        appt.assessmentType!.trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    if (appt.exercises.isNotEmpty)
                                      Text(
                                        '${appt.exercises.length} exercise${appt.exercises.length == 1 ? '' : 's'}',
                                        style: GoogleFonts.inter(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _showSessionDetail(context, appt, index, patientName),
                                icon: const Icon(
                                  Icons.description_outlined,
                                  size: 14,
                                  color: Color(0XFFFFBB39),
                                ),
                                label: Text(
                                  'View Notes',
                                  style: GoogleFonts.roboto(
                                    color: const Color(0XFFFFBB39),
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  minimumSize: Size.zero,
                                  side: const BorderSide(
                                    color: Color(0XFFFFBB39),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    ),
    );
  }

  Widget _infoRow(String label, String value) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label : ',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0XFF0A3547),
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Color(0XFF5A5A5A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeditationsSection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UserApiService().fetchMeditations(patientId!),
      builder: (context, snap) {
        final meds = snap.data ?? [];
        if (meds.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            const Text(
              "Meditations Allotted :",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0XFF0A3547),
              ),
            ),
            const SizedBox(height: 10),
            ...meds.map((m) {
              final meta = [
                if ((m['type'] ?? '').toString().isNotEmpty) m['type'],
                if ((m['level'] ?? '').toString().isNotEmpty) m['level'],
                if (m['duration'] != null) '${m['duration']} min',
                if ((m['frequency'] ?? '').toString().isNotEmpty)
                  m['frequency'],
              ].join(' • ');
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4)
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 38,
                      width: 38,
                      decoration: const BoxDecoration(
                          color: Color(0x143FA5B1), shape: BoxShape.circle),
                      child: const Icon(Icons.self_improvement,
                          color: Color(0xFF3FA5B1), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((m['name'] ?? '').toString(),
                              style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0XFF0A3547))),
                          if (meta.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(meta,
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    color: Color(0xFF8A8A8A))),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildExerciseCard(ExerciseDetailModel ex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ex.imageUrl != null
                ? Image.network(ex.imageUrl!,
                    width: 72, height: 56, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _exercisePlaceholder())
                : _exercisePlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ex.exerciseName,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0XFF0A3547),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (ex.duration != null) ...[
                      const Icon(Icons.access_time,
                          size: 13, color: Color(0XFFE8AC2A)),
                      const SizedBox(width: 3),
                      Text(
                        '${ex.duration} Mins',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0XFF5A5A5A)),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (ex.reps != null) ...[
                      const Icon(Icons.local_fire_department,
                          size: 13, color: Color(0XFFE8AC2A)),
                      const SizedBox(width: 3),
                      Text(
                        '${ex.reps} Reps',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0XFF5A5A5A)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _exercisePlaceholder() {
    return Container(
      width: 72,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.play_circle_outline,
          color: Color(0xFF3FA5B1), size: 28),
    );
  }

  void _showSessionDetail(
      BuildContext context, AppointmentModel appt, int index, String patientName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => _SessionDetailSheet(
          appt: appt,
          sessionIndex: index,
          patientName: patientName,
        ),
      ),
    );
  }
}

class _SessionDetailSheet extends StatefulWidget {
  final AppointmentModel appt;
  final int sessionIndex;
  final String patientName;

  const _SessionDetailSheet({
    required this.appt,
    required this.sessionIndex,
    required this.patientName,
  });

  @override
  State<_SessionDetailSheet> createState() => _SessionDetailSheetState();
}

class _SessionDetailSheetState extends State<_SessionDetailSheet> {
  final _service = ClinicalNotesService();
  ClinicalNotesModel? _notes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      final notes =
          await _service.fetchClinicalNotes(widget.appt.appointmentId);
      if (mounted) setState(() { _notes = notes; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appt = widget.appt;
    final sessionLabel =
        'Session ${widget.sessionIndex + 1}  •  ${appt.monthLabel} ${appt.dayLabel}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  sessionLabel,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Color(0XFF0A3547),
                  ),
                ),
              ),
              if (_notes != null)
                IconButton(
                  tooltip: 'Download Clinical Notes PDF',
                  icon: const Icon(Icons.picture_as_pdf_outlined,
                      color: Color(0xFF3FA5B1)),
                  onPressed: () => ReportPdfService().shareClinicalNotes(
                    _notes!,
                    patientName: widget.patientName,
                    appointmentLabel: sessionLabel,
                  ),
                ),
            ],
          ),
          const Divider(height: 20),

          // Prescription details
          if (appt.diet != null) ...[
            _label('Diet'),
            Text(appt.diet!,
                style: const TextStyle(fontSize: 13, color: Color(0xFF555454))),
            const SizedBox(height: 10),
          ],
          if (appt.lifestyle != null) ...[
            _label('Lifestyle'),
            Text(appt.lifestyle!,
                style: const TextStyle(fontSize: 13, color: Color(0xFF555454))),
            const SizedBox(height: 10),
          ],
          if (appt.exercises.isNotEmpty) ...[
            _label('Exercises (${appt.exercises.length})'),
            ...appt.exercises.map(
              (e) => Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 4),
                child: Text('• ${e.exerciseName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF555454))),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Clinical notes section
          const Divider(height: 20),
          _label('Clinical Notes'),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_notes == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text('No clinical notes recorded for this session.',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
            )
          else ...[
            if (_notes!.comment != null && _notes!.comment!.isNotEmpty) ...[
              _label('Assessment'),
              Text(_notes!.comment!,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF555454))),
              const SizedBox(height: 10),
            ],
            if (_notes!.recommendedExercises != null &&
                _notes!.recommendedExercises!.isNotEmpty) ...[
              _label('Recommended Exercises'),
              Text(_notes!.recommendedExercises!,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF555454))),
              const SizedBox(height: 10),
            ],
            if (_notes!.recommendedTests != null &&
                _notes!.recommendedTests!.isNotEmpty) ...[
              _label('Recommended Tests'),
              Text(_notes!.recommendedTests!,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF555454))),
              const SizedBox(height: 10),
            ],
          ],

          if (appt.diet == null &&
              appt.lifestyle == null &&
              appt.exercises.isEmpty &&
              !_loading &&
              _notes == null)
            const Text('No details recorded for this session.',
                style: TextStyle(color: Colors.grey)),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Color(0XFF0A3547),
          ),
        ),
      );
}
