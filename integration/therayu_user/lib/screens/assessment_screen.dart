import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/assessment/assessment_bloc.dart';
import 'package:therayu_user/blocs/assessment/assessment_event.dart';
import 'package:therayu_user/blocs/assessment/assessment_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/assessment_model.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/report/report_pdf_service.dart';
import 'package:therayu_user/utils/colors.dart';

class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AssessmentBloc()..add(LoadAssessments()),
      child: const _AssessmentView(),
    );
  }
}

class _AssessmentView extends StatelessWidget {
  const _AssessmentView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.rowMyAssessments,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          BlocBuilder<AssessmentBloc, AssessmentState>(
            builder: (ctx, state) => IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Color(primaryColor)),
              onPressed: () => ctx.read<AssessmentBloc>().add(LoadAssessments()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AssessmentBloc, AssessmentState>(
        builder: (context, state) {
          if (state is AssessmentLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(secondaryColor)),
            );
          }
          if (state is AssessmentError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      t.assessmentsLoadError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular', color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () =>
                          context.read<AssessmentBloc>().add(LoadAssessments()),
                      child: Text(t.actionRetry),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is AssessmentLoaded) {
            if (state.assessments.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.assignment_outlined, size: 56, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      t.noAssessments,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 15,
                          color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.noAssessmentsBody,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 12,
                          color: Colors.grey),
                    ),
                  ],
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              // First row is the latest progressive (follow-up) assessment, so
              // the patient sees their follow-up alongside the initial ones.
              itemCount: state.assessments.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i == 0) return const _ProgressiveFollowUpCard();
                return _AssessmentCard(assessment: state.assessments[i - 1]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

/// Shows the latest progressive (follow-up) assessment. Renders nothing on the
/// 1st session (no follow-up yet) — it only appears from the 2nd session on.
class _ProgressiveFollowUpCard extends StatefulWidget {
  const _ProgressiveFollowUpCard();

  @override
  State<_ProgressiveFollowUpCard> createState() =>
      _ProgressiveFollowUpCardState();
}

class _ProgressiveFollowUpCardState extends State<_ProgressiveFollowUpCard> {
  late final Future<Map<String, dynamic>> _future = _load();

  Future<Map<String, dynamic>> _load() async {
    try {
      final userId = await AppointmentService().getUserId();
      return await ApiService().getProgressUpdate(userId);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: RichText(
          text: TextSpan(children: [
            TextSpan(
                text: '$k : ',
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    color: Color(0xFF797373),
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            TextSpan(
                text: v,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    color: Color(primaryColor),
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snap) {
        final data = snap.data;
        final current = data?['current'] as Map<String, dynamic>?;
        // 1st session (no progressive assessment) → show nothing.
        if (current == null) return const SizedBox.shrink();

        final improvements =
            (current['improvements'] as List?)?.map((e) => '$e').toList() ??
                const [];
        final functional = (current['functionalActivities'] as List?)
                ?.map((e) => '$e')
                .toList() ??
            const [];
        final rows = <Widget>[
          if (current['painLevel'] != null)
            _row(t.painLevel, '${current['painLevel']}/10'),
          if (current['mobility'] != null)
            _row(t.mobility, '${current['mobility']}%'),
          if ((current['mobilityCompared'] ?? '').toString().isNotEmpty)
            _row(t.progProgress, '${current['mobilityCompared']}'),
          if ((current['focus'] ?? '').toString().isNotEmpty)
            _row(t.focus, '${current['focus']}'),
          if (improvements.isNotEmpty)
            _row(t.improvement, improvements.join(', ')),
          if (functional.isNotEmpty)
            _row(t.functionActivity, functional.join(', ')),
        ];

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(secondaryColor).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: const Color(secondaryColor).withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.trending_up,
                      size: 18, color: Color(secondaryColor)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(t.latestFollowUp,
                        style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Color(primaryColor))),
                  ),
                  if ((current['date'] ?? '').toString().isNotEmpty)
                    Text('${current['date']}',
                        style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 11,
                            color: Color(0xFF939393))),
                ],
              ),
              const SizedBox(height: 10),
              ...rows,
            ],
          ),
        );
      },
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  final AssessmentModel assessment;
  const _AssessmentCard({required this.assessment});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(primaryColor).withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(secondaryColor).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.assignment_outlined,
                      size: 20, color: Color(secondaryColor)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.typeLabel,
                        style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(primaryColor),
                        ),
                      ),
                      if (assessment.doctorName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Dr. ${assessment.doctorName}',
                          style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12,
                              color: Color(inactiveColor)),
                        ),
                      ],
                    ],
                  ),
                ),
                if (assessment.appointmentDate != null)
                  Text(
                    _formatDate(assessment.appointmentDate!),
                    style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 11,
                        color: Color(inactiveColor)),
                  ),
              ],
            ),

            // Type chips
            if (assessment.types.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: assessment.types.map((t) => _TypeChip(t)).toList(),
              ),
            ],

            // Key highlights
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            if (assessment.vasSiteOfPain != null)
              _DetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Site of Pain',
                  value: assessment.vasSiteOfPain!),
            if (assessment.vasAtRest != null)
              _DetailRow(
                  icon: Icons.accessibility_new_rounded,
                  label: 'VAS at Rest',
                  value: '${assessment.vasAtRest}/10'),
            if (assessment.vasOnActivity != null)
              _DetailRow(
                  icon: Icons.directions_run_rounded,
                  label: 'VAS on Activity',
                  value: '${assessment.vasOnActivity}/10'),
            if (assessment.doshaImbalance != null)
              _DetailRow(
                  icon: Icons.spa_outlined,
                  label: 'Dosha Imbalance',
                  value: assessment.doshaImbalance!),
            if (assessment.nadiGati != null)
              _DetailRow(
                  icon: Icons.favorite_outline,
                  label: 'Nadi Gati',
                  value: assessment.nadiGati!),
            if (assessment.otherComplaints != null &&
                assessment.otherComplaints!.isNotEmpty)
              _DetailRow(
                  icon: Icons.chat_bubble_outline,
                  label: 'Complaints',
                  value: assessment.otherComplaints!),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                AppLocalizations.of(context).tapToViewDetails,
                style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 11,
                    color: const Color(secondaryColor).withValues(alpha: 0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AssessmentDetailSheet(assessment: assessment),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _TypeChip extends StatelessWidget {
  final String type;
  const _TypeChip(this.type);

  Color get _color {
    switch (type) {
      case 'PHYSIOTHERAPY': return const Color(0xFF1E88E5);
      case 'AYURVEDIC': return const Color(0xFF43A047);
      case 'NEUROLOGICAL': return const Color(0xFF8E24AA);
      case 'COMMUNITY': return const Color(0xFFE53935);
      default: return const Color(secondaryColor);
    }
  }

  String get _label {
    switch (type) {
      case 'PHYSIOTHERAPY': return 'Physiotherapy';
      case 'AYURVEDIC': return 'Ayurvedic';
      case 'NEUROLOGICAL': return 'Neurological';
      case 'COMMUNITY': return 'Community';
      default: return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _label,
        style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: _color),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: const Color(secondaryColor)),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(primaryColor)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 12,
                  color: Color(inactiveColor)),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssessmentDetailSheet extends StatelessWidget {
  final AssessmentModel assessment;
  const _AssessmentDetailSheet({required this.assessment});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      assessment.typeLabel,
                      style: const TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(primaryColor)),
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context).downloadAsPdf,
                    icon: const Icon(Icons.download_rounded, color: Color(secondaryColor)),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final t = AppLocalizations.of(context);
                      try {
                        await ReportPdfService().shareAssessmentReport(assessment);
                      } catch (_) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(t.pdfGenerateFailed)),
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(inactiveColor)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.all(20),
                children: [
                  if (assessment.doctorName != null)
                    _SheetRow(label: 'Doctor', value: 'Dr. ${assessment.doctorName}'),
                  if (assessment.doctorSpecialty != null)
                    _SheetRow(label: 'Specialty', value: assessment.doctorSpecialty!),
                  if (assessment.appointmentDate != null)
                    _SheetRow(
                        label: 'Appointment',
                        value: _formatDate(assessment.appointmentDate!)),
                  // ── Chief Complaints ──────────────────────────────
                  if ((assessment.chiefComplaint?.isNotEmpty ?? false) ||
                      (assessment.otherComplaints?.isNotEmpty ?? false) ||
                      (assessment.historyOfPresentIllness?.isNotEmpty ?? false)) ...[
                    _header('Chief Complaints'),
                    if (assessment.chiefComplaint?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Chief Complaint', value: assessment.chiefComplaint!),
                    if (assessment.chiefComplaintDuration != null)
                      _SheetRow(
                          label: 'Duration',
                          value: '${assessment.chiefComplaintDuration} month(s)'),
                    if (assessment.chiefComplaintOnset?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Onset', value: assessment.chiefComplaintOnset!),
                    if (assessment.chiefComplaintSeverity != null)
                      _SheetRow(
                          label: 'Severity', value: '${assessment.chiefComplaintSeverity}'),
                    if (assessment.otherComplaints?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Other Complaints', value: assessment.otherComplaints!),
                    if (assessment.historyOfPresentIllness?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'History of Present Illness',
                          value: assessment.historyOfPresentIllness!),
                  ],
                  // ── Pain Assessment (VAS) ─────────────────────────
                  if (assessment.vasAtRest != null ||
                      assessment.vasOnActivity != null ||
                      (assessment.vasSiteOfPain?.isNotEmpty ?? false) ||
                      (assessment.vasQualityOfPain?.isNotEmpty ?? false) ||
                      (assessment.vasTemporalVariation?.isNotEmpty ?? false)) ...[
                    _header('Pain Assessment'),
                    if (assessment.vasAtRest != null)
                      _SheetRow(label: 'VAS at Rest', value: '${assessment.vasAtRest}/10'),
                    if (assessment.vasOnActivity != null)
                      _SheetRow(
                          label: 'VAS on Activity',
                          value: '${assessment.vasOnActivity}/10'),
                    if (assessment.vasPrecipitatingFactor?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Precipitating Factor',
                          value: assessment.vasPrecipitatingFactor!),
                    if (assessment.vasQualityOfPain?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Quality of Pain', value: assessment.vasQualityOfPain!),
                    if (assessment.vasSiteOfPain?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Site of Pain', value: assessment.vasSiteOfPain!),
                    if (assessment.vasTemporalVariation?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Temporal Variation',
                          value: assessment.vasTemporalVariation!),
                  ],
                  // ── Range of Motion ───────────────────────────────
                  if ((assessment.affectedRom?.isNotEmpty ?? false) ||
                      (assessment.comparedRom?.isNotEmpty ?? false) ||
                      (assessment.romSiteOfPain?.isNotEmpty ?? false)) ...[
                    _header('Range of Motion'),
                    if (assessment.romSiteOfPain?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Site', value: assessment.romSiteOfPain!),
                    if (assessment.affectedRom?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Affected ROM', value: assessment.affectedRom!),
                    if (assessment.comparedRom?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Compared ROM', value: assessment.comparedRom!),
                  ],
                  // ── Posture & Gait ────────────────────────────────
                  if ((assessment.posturalAnteriorView?.isNotEmpty ?? false) ||
                      (assessment.posturalLateralView?.isNotEmpty ?? false) ||
                      (assessment.posturalPosteriorView?.isNotEmpty ?? false) ||
                      (assessment.gaitAssessment?.isNotEmpty ?? false)) ...[
                    _header('Posture & Gait'),
                    if (assessment.posturalAnteriorView?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Anterior View',
                          value: assessment.posturalAnteriorView!),
                    if (assessment.posturalLateralView?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Lateral View', value: assessment.posturalLateralView!),
                    if (assessment.posturalPosteriorView?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Posterior View',
                          value: assessment.posturalPosteriorView!),
                    if (assessment.gaitAssessment?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Gait', value: assessment.gaitAssessment!),
                  ],
                  // ── Personal & Past History ───────────────────────
                  if ((assessment.appetite?.isNotEmpty ?? false) ||
                      (assessment.sleep?.isNotEmpty ?? false) ||
                      (assessment.diet?.isNotEmpty ?? false) ||
                      (assessment.bowel?.isNotEmpty ?? false) ||
                      (assessment.bladder?.isNotEmpty ?? false) ||
                      (assessment.pastMedicalName?.isNotEmpty ?? false) ||
                      (assessment.pastSurgeryName?.isNotEmpty ?? false) ||
                      (assessment.familyDisease?.isNotEmpty ?? false)) ...[
                    _header('Personal & Past History'),
                    if (assessment.appetite?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Appetite', value: assessment.appetite!),
                    if (assessment.sleep?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Sleep', value: assessment.sleep!),
                    if (assessment.diet?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Diet', value: assessment.diet!),
                    if (assessment.bowel?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Bowel', value: assessment.bowel!),
                    if (assessment.bladder?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Bladder', value: assessment.bladder!),
                    if (assessment.pastMedicalName?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Past Medical', value: assessment.pastMedicalName!),
                    if (assessment.pastSurgeryName?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Past Surgery', value: assessment.pastSurgeryName!),
                    if (assessment.familyDisease?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Family History', value: assessment.familyDisease!),
                    if (assessment.physiotherapyTakenBefore == true)
                      _SheetRow(label: 'Physiotherapy Before', value: 'Yes'),
                  ],
                  // ── Ayurvedic ─────────────────────────────────────
                  if ((assessment.nadiGati?.isNotEmpty ?? false) ||
                      (assessment.doshaImbalance?.isNotEmpty ?? false)) ...[
                    _header('Ayurvedic'),
                    if (assessment.nadiGati?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Nadi Gati', value: assessment.nadiGati!),
                    if (assessment.doshaImbalance?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Dosha Imbalance', value: assessment.doshaImbalance!),
                  ],

                  // ── Neurological (Higher Mental Functions) ─────────
                  if ((assessment.memory?.isNotEmpty ?? false) ||
                      (assessment.speech?.isNotEmpty ?? false) ||
                      (assessment.tremors?.isNotEmpty ?? false) ||
                      (assessment.balanceTest?.isNotEmpty ?? false) ||
                      assessment.neuroGcs != null ||
                      assessment.emotionalStatus != null) ...[
                    _header('Neurological'),
                    if (assessment.neuroGcs != null)
                      _SheetRow(label: 'GCS', value: '${assessment.neuroGcs}'),
                    if (assessment.neuroIq != null)
                      _SheetRow(label: 'IQ', value: '${assessment.neuroIq}'),
                    if (assessment.memory?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Memory', value: assessment.memory!),
                    if (assessment.speech?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Speech', value: assessment.speech!),
                    if (assessment.emotionalStatus != null)
                      _SheetRow(
                          label: 'Emotional Status',
                          value: assessment.emotionalStatus! ? 'Present' : 'Absent'),
                    if (assessment.delusion != null)
                      _SheetRow(
                          label: 'Delusion',
                          value: assessment.delusion! ? 'Present' : 'Absent'),
                    if (assessment.hallucination != null)
                      _SheetRow(
                          label: 'Hallucination',
                          value: assessment.hallucination! ? 'Present' : 'Absent'),
                    if (assessment.tremors?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Tremors', value: assessment.tremors!),
                    if (assessment.synergyUpperLimb?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Synergy (Upper Limb)',
                          value: assessment.synergyUpperLimb!),
                    if (assessment.synergyLowerLimb?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Synergy (Lower Limb)',
                          value: assessment.synergyLowerLimb!),
                    if (assessment.balanceTest?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Balance Test', value: assessment.balanceTest!),
                  ],

                  // ── Community (Postnatal / Obstetric) ──────────────
                  if (assessment.obstetricGScore != null ||
                      (assessment.previousPregnancy?.isNotEmpty ?? false) ||
                      (assessment.maritalStatus?.isNotEmpty ?? false) ||
                      (assessment.menstrualHistory?.isNotEmpty ?? false)) ...[
                    _header('Postnatal / Obstetric'),
                    if (assessment.obstetricGScore != null)
                      _SheetRow(
                          label: 'Obstetric Score (G/L/P/A)',
                          value:
                              '${assessment.obstetricGScore ?? '-'} / ${assessment.obstetricLScore ?? '-'} / ${assessment.obstetricPScore ?? '-'} / ${assessment.obstetricAScore ?? '-'}'),
                    if (assessment.previousPregnancy?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Previous Pregnancy',
                          value: assessment.previousPregnancy!),
                    if (assessment.maritalStatus?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'Marital Status', value: assessment.maritalStatus!),
                    if (assessment.durationOfMarriageInYears != null)
                      _SheetRow(
                          label: 'Duration of Marriage',
                          value: '${assessment.durationOfMarriageInYears} year(s)'),
                    if (assessment.consanguinity != null)
                      _SheetRow(
                          label: 'Consanguinity', value: '${assessment.consanguinity}'),
                    if (assessment.menstrualHistory?.trim().isNotEmpty ?? false)
                      _SheetRow(
                          label: 'Menstrual History',
                          value: assessment.menstrualHistory!),
                    if (assessment.lmp?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'LMP', value: assessment.lmp!),
                    if (assessment.edd?.trim().isNotEmpty ?? false)
                      _SheetRow(label: 'EDD', value: assessment.edd!),
                  ],

                  // ── Diagnosis ──────────────────────────────────────
                  if (assessment.confirmatoryDiagnosis?.trim().isNotEmpty ??
                      false) ...[
                    _header('Diagnosis'),
                    _SheetRow(
                        label: 'Confirmatory Diagnosis',
                        value: assessment.confirmatoryDiagnosis!),
                  ],

                  // ── Previous History ──────────────────────────────
                  if (assessment.hasPreviousHistory) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Previous History',
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (assessment.medicalConditions.isNotEmpty)
                      _SheetRow(
                        label: 'Medical History'
                            '${(assessment.medicalSince?.trim().isNotEmpty ?? false) ? ' (since ${assessment.medicalSince})' : ''}',
                        value: assessment.medicalConditions.join(', '),
                      ),
                    if (assessment.surgicalProcedures.isNotEmpty)
                      _SheetRow(
                        label: 'Surgical History'
                            '${(assessment.surgicalSince?.trim().isNotEmpty ?? false) ? ' (since ${assessment.surgicalSince})' : ''}',
                        value: assessment.surgicalProcedures.join(', '),
                      ),
                    if (assessment.currentMedications.isNotEmpty)
                      _SheetRow(
                        label: 'Current Medications',
                        value: assessment.currentMedications.join(', '),
                      ),
                    if (assessment.additionalMedications?.trim().isNotEmpty ??
                        false)
                      _SheetRow(
                        label: 'Additional Medications',
                        value: assessment.additionalMedications!,
                      ),
                    if (assessment.drugAllergies?.trim().isNotEmpty ?? false)
                      _SheetRow(
                        label: 'Drug Allergies',
                        value: assessment.drugAllergies!,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Widget _header(String title) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Color(primaryColor),
          ),
        ),
      );
}

class _SheetRow extends StatelessWidget {
  final String label;
  final String value;
  const _SheetRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
                letterSpacing: 0.4),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 13,
                color: Color(primaryColor)),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: Colors.grey.shade100),
        ],
      ),
    );
  }
}
