/// Professional, standardised HTML report templates for the Therayu User app.
///
/// Produces a clean clinical-document layout (letterhead, patient bar, titled
/// sections, key/value rows) that [ReportPdfService] converts to PDF. Empty
/// values are skipped so output always reads like a finished report.
library;

import 'package:therayu_user/models/assessment_model.dart';
import 'package:therayu_user/models/user_profile/doctor_diagnosis_model.dart';
import 'package:therayu_user/models/user_profile/treatment_plan_model.dart';
import 'package:therayu_user/models/user_profile/medical_report_model.dart';

const String _brandTeal = '#3FA5B1';
const String _ink = '#0A3547';
const String _muted = '#6B7280';
const String _line = '#E2E8F0';

/// Base64 `data:` URI of the Therayu logo, set by ReportPdfService before a
/// report is built. Empty until loaded — the header falls back to text only.
String reportLogoDataUri = '';

String _esc(Object? v) {
  if (v == null) return '';
  return v
      .toString()
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}

bool _empty(Object? v) {
  if (v == null) return true;
  final s = v.toString().trim();
  return s.isEmpty || s == 'null' || s == '[]';
}

String _yesNo(Object? v) {
  if (v == null) return '';
  if (v is bool) return v ? 'Yes' : 'No';
  final s = v.toString().toLowerCase();
  if (s == 'true' || s == 'present' || s == 'yes') return 'Yes';
  if (s == 'false' || s == 'absent' || s == 'no') return 'No';
  return v.toString();
}

String row(String label, Object? value, {bool yesNo = false}) {
  final v = yesNo
      ? _yesNo(value)
      : (value is List ? value.join(', ') : value?.toString());
  if (_empty(v)) return '';
  return '''
  <tr><td class="k">${_esc(label)}</td><td class="v">${_esc(v)}</td></tr>''';
}

String section(String title, List<String> rows) {
  final body = rows.where((r) => r.trim().isNotEmpty).join('\n');
  if (body.trim().isEmpty) return '';
  return '''
  <div class="section">
    <div class="section-title">${_esc(title)}</div>
    <table class="kv">$body</table>
  </div>''';
}

String document({
  required String reportTitle,
  required String body,
  String? patientName,
  String? doctorName,
  String? clinicName,
  String? dateText,
}) {
  String meta(String label, String? value) =>
      _empty(value) ? '' : '<div><span>${_esc(label)}</span>${_esc(value)}</div>';
  final printedOn = dateText ?? _today();
  return '''
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
  * { box-sizing: border-box; }
  body { font-family: Helvetica, Arial, sans-serif; color: $_ink; margin: 0; font-size: 12px; }
  .page { padding: 28px 30px; }
  .head { display: flex; justify-content: space-between; align-items: center;
          border-bottom: 3px solid $_brandTeal; padding-bottom: 12px; }
  .brandwrap { display: flex; align-items: center; gap: 10px; }
  .brandwrap img { width: 42px; height: 42px; object-fit: contain; }
  .brand { font-size: 24px; font-weight: 800; color: $_brandTeal; letter-spacing: .5px; line-height: 1.1; }
  .brand small { display:block; font-size: 10px; font-weight: 500; color: $_muted; letter-spacing: 2px; }
  .clinic { text-align: right; font-size: 11px; color: $_muted; max-width: 240px; }
  .title { text-align: center; font-size: 16px; font-weight: 700; margin: 16px 0 4px;
           text-transform: uppercase; letter-spacing: 1px; }
  .title-rule { height:2px; width:60px; background:$_brandTeal; margin: 0 auto 14px; }
  .patient { display: flex; flex-wrap: wrap; gap: 6px 26px; background: #F1F8F9;
             border: 1px solid $_line; border-radius: 8px; padding: 10px 14px; margin-bottom: 16px; }
  .patient div { font-size: 12px; } .patient span { color: $_muted; margin-right: 6px; }
  .section { margin-bottom: 14px; page-break-inside: avoid; }
  .section-title { font-size: 12px; font-weight: 700; color: #fff; background: $_brandTeal;
                   padding: 5px 10px; border-radius: 4px; text-transform: uppercase; letter-spacing: .5px; }
  table.kv { width: 100%; border-collapse: collapse; margin-top: 6px; }
  table.kv td { padding: 5px 10px; border-bottom: 1px solid $_line; vertical-align: top; }
  td.k { width: 38%; color: $_muted; font-weight: 600; } td.v { width: 62%; }
  table.grid { width: 100%; border-collapse: collapse; margin-top: 6px; }
  table.grid th { background: #F1F8F9; color: $_ink; font-size: 11px; text-align: left;
                  padding: 6px 10px; border-bottom: 2px solid $_brandTeal; }
  table.grid td { padding: 6px 10px; border-bottom: 1px solid $_line; font-size: 11px; }
  .foot { margin-top: 28px; border-top: 1px solid $_line; padding-top: 10px;
          display: flex; justify-content: space-between; font-size: 10px; color: $_muted; }
  .disclaimer { font-size: 9px; color: $_muted; margin-top: 6px; }
</style></head><body><div class="page">
  <div class="head">
    <div class="brandwrap">
      ${reportLogoDataUri.isEmpty ? '' : '<img src="$reportLogoDataUri" alt="Therayu"/>'}
      <div class="brand">Therayu<small>HEALTHCARE</small></div>
    </div>
    <div class="clinic">${_empty(clinicName) ? 'Therayu Clinic' : _esc(clinicName)}</div>
  </div>
  <div class="title">${_esc(reportTitle)}</div>
  <div class="title-rule"></div>
  <div class="patient">
    ${meta('Patient', patientName)}
    ${meta('Date', printedOn)}
    ${meta('Consultant', doctorName)}
  </div>
  $body
  <div class="foot">
    <div>Generated by Therayu • $printedOn</div>
    <div>This is a computer-generated report.</div>
  </div>
  <div class="disclaimer">This report is confidential and intended solely for the named patient and their care team.</div>
</div></body></html>''';
}

String _today() {
  final n = DateTime.now();
  const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${n.day} ${m[n.month - 1]} ${n.year}';
}

String _date(DateTime? d) {
  if (d == null) return '';
  const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

// ── Assessment report ──────────────────────────────────────────────────────
String assessmentReportHtml(AssessmentModel a, {String? patientName}) {
  final sections = <String>[
    section('Chief Complaint', [
      row('Complaint', a.chiefComplaint),
      row('Duration', a.chiefComplaintDuration),
      row('Onset', a.chiefComplaintOnset),
      row('Severity (0-10)', a.chiefComplaintSeverity),
      row('Other Complaints', a.otherComplaints),
      row('History of Present Illness', a.historyOfPresentIllness),
    ]),
    section('Pain Assessment (VAS)', [
      row('Pain at Rest', a.vasAtRest),
      row('Pain on Activity', a.vasOnActivity),
      row('Onset', a.vasOnset),
      row('Precipitating Factor', a.vasPrecipitatingFactor),
      row('Quality of Pain', a.vasQualityOfPain),
      row('Site of Pain', a.vasSiteOfPain),
      row('Temporal Variation', a.vasTemporalVariation),
    ]),
    section('Range of Motion & Posture', [
      row('Site (ROM)', a.romSiteOfPain),
      row('Affected ROM', a.affectedRom),
      row('Compared ROM', a.comparedRom),
      row('Anterior View', a.posturalAnteriorView),
      row('Lateral View', a.posturalLateralView),
      row('Posterior View', a.posturalPosteriorView),
      row('Gait Assessment', a.gaitAssessment),
    ]),
    section('General Health', [
      row('Sleep', a.sleep),
      row('Appetite', a.appetite),
      row('Diet', a.diet),
      row('Bowel', a.bowel),
      row('Bladder', a.bladder),
    ]),
    section('Neurological Examination', [
      row('GCS', a.neuroGcs),
      row('IQ', a.neuroIq),
      row('Memory', a.memory),
      row('Speech', a.speech),
      row('Emotional Status', a.emotionalStatus, yesNo: true),
      row('Delusion', a.delusion, yesNo: true),
      row('Hallucination', a.hallucination, yesNo: true),
      row('Tremors', a.tremors),
      row('Upper Limb Synergy', a.synergyUpperLimb),
      row('Lower Limb Synergy', a.synergyLowerLimb),
      row('Balance Test', a.balanceTest),
    ]),
    section('Obstetric / Postnatal', [
      row('Obstetric Score (G/L/P/A)',
          '${a.obstetricGScore ?? '-'} / ${a.obstetricLScore ?? '-'} / ${a.obstetricPScore ?? '-'} / ${a.obstetricAScore ?? '-'}'),
      row('Previous Pregnancy', a.previousPregnancy),
      row('Marital Status', a.maritalStatus),
      row('Duration of Marriage (yrs)', a.durationOfMarriageInYears),
      row('Consanguinity', a.consanguinity),
      row('Menstrual History', a.menstrualHistory),
      row('LMP', a.lmp),
      row('EDD', a.edd),
    ]),
    section('Ayurvedic Examination', [
      row('Nadi Gati', a.nadiGati),
      row('Dosha Imbalance', a.doshaImbalance),
    ]),
    section('Past & Personal History', [
      row('Medical Conditions', a.medicalConditions),
      row('Medical Since', a.medicalSince),
      row('Surgical Procedures', a.surgicalProcedures),
      row('Surgical Since', a.surgicalSince),
      row('Current Medications', a.currentMedications),
      row('Additional Medications', a.additionalMedications),
      row('Drug Allergies', a.drugAllergies),
      row('Past Medical', a.pastMedicalName),
      row('Past Surgery', a.pastSurgeryName),
      row('Family History', a.familyDisease),
      row('Physiotherapy Before', a.physiotherapyTakenBefore, yesNo: true),
    ]),
    section('Diagnosis', [
      row('Confirmatory Diagnosis', a.confirmatoryDiagnosis),
    ]),
  ];
  final body = sections.where((s) => s.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Assessment Report',
    body: body.isEmpty
        ? '<p style="color:$_muted">No assessment data recorded.</p>'
        : body,
    patientName: patientName,
    doctorName: a.doctorName,
    clinicName: a.doctorSpecialty,
    dateText: _date(a.assessmentDate ?? a.appointmentDate),
  );
}

// ── Shared table helper ────────────────────────────────────────────────────
String tableBlock(String title, List<String> headers, List<List<String>> rows) {
  if (rows.isEmpty) return '';
  final head = headers.map((h) => '<th>${_esc(h)}</th>').join();
  final body = rows
      .map((r) => '<tr>${r.map((c) => '<td>${_esc(c)}</td>').join()}</tr>')
      .join();
  return '''
  <div class="section">
    <div class="section-title">${_esc(title)}</div>
    <table class="grid"><thead><tr>$head</tr></thead><tbody>$body</tbody></table>
  </div>''';
}

// ── Prescription report ─────────────────────────────────────────────────────
String prescriptionHtml(
  List<MedicineModel> medicines, {
  String? patientName,
  String? doctorName,
  String? doctorSpecialty,
}) {
  final rows = medicines
      .map((m) => [
            m.dosage.trim().isNotEmpty ? '${m.name} (${m.dosage})' : m.name,
            m.frequencyLabel,
            m.xDays > 0 ? '${m.xDays} day(s)' : '-',
          ])
      .toList();
  final body = rows.isEmpty
      ? '<p style="color:$_muted">No medicines prescribed.</p>'
      : tableBlock('Prescribed Medicines',
          const ['Medicine', 'Frequency', 'Duration'], rows);
  return document(
    reportTitle: 'Prescription (Rx)',
    body: body,
    patientName: patientName,
    doctorName: doctorName,
    clinicName: doctorSpecialty,
  );
}

// ── Consultation summary report ─────────────────────────────────────────────
String consultationSummaryHtml(
  DoctorDiagnosisModel d, {
  TreatmentPlanModel? plan,
  String? patientName,
}) {
  final s = d.diagnosisSummary;
  final sections = <String>[
    section('Diagnosis', [
      row('Condition', s.condition),
      row('Affected Area', s.affectedArea),
      row('Severity', s.severity),
      row('Duration', s.duration > 0 ? '${s.duration} month(s)' : null),
      row('Probable Cause', s.probableCause),
    ]),
    if (d.prescribedMedicines.isNotEmpty)
      tableBlock(
        'Prescribed Medicines',
        const ['Medicine', 'Frequency', 'Duration'],
        d.prescribedMedicines
            .map((m) => [
                  m.dosage.trim().isNotEmpty
                      ? '${m.name} (${m.dosage})'
                      : m.name,
                  m.frequencyLabel,
                  m.xDays > 0 ? '${m.xDays} day(s)' : '-',
                ])
            .toList(),
      ),
    if (plan != null) ...[
      section('Treatment Plan', [
        row('Consulting Doctor', plan.consultingDoctor),
        row('Physiotherapist', plan.physiotherapist),
        row('Mode', plan.mode),
        row('Duration', '${plan.duration.inDays} day(s)'),
        row('Frequency', '${plan.frequency} session(s)/week'),
        row('Review Date', _date(plan.reviewDate)),
        row('Advice', plan.tip),
      ]),
      if (plan.treatmentSessions.isNotEmpty)
        tableBlock(
          'Treatment Sessions',
          const ['Focus Area', 'Key Exercise', 'Duration'],
          plan.treatmentSessions
              .map((t) => [t.focusArea, t.keyExercise, '${t.duration} min/day'])
              .toList(),
        ),
      if (plan.exerciseAllotted.isNotEmpty)
        tableBlock(
          'Exercises Allotted',
          const ['Exercise', 'Duration', 'Reps'],
          plan.exerciseAllotted
              .map((e) => [e.exercise, e.duration, e.reps])
              .toList(),
        ),
    ],
  ];
  final body = sections.where((s) => s.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Consultation Summary',
    body: body.isEmpty
        ? '<p style="color:$_muted">No consultation details recorded.</p>'
        : body,
    patientName: patientName,
    doctorName: d.doctor.doctorName,
    clinicName: d.doctor.speciality,
  );
}

// ── Lab / diagnostic report ─────────────────────────────────────────────────
String diagnosticReportsHtml(
  List<MedicalReportModel> diagnostic,
  List<MedicalReportModel> clinicalTests, {
  String? patientName,
}) {
  List<List<String>> rowsOf(List<MedicalReportModel> list) => list
      .map((r) => [
            r.type,
            r.reportedBy,
            _date(r.date),
            (r.verifiedByDoctor ?? false) ? 'Verified' : 'Pending',
          ])
      .toList();
  final blocks = <String>[
    tableBlock('Diagnostic Reports',
        const ['Type', 'Reported By', 'Date', 'Status'], rowsOf(diagnostic)),
    tableBlock('Clinical Tests',
        const ['Type', 'Reported By', 'Date', 'Status'], rowsOf(clinicalTests)),
  ];
  final body = blocks.where((b) => b.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Diagnostic & Lab Reports',
    body: body.isEmpty
        ? '<p style="color:$_muted">No reports on record.</p>'
        : '$body<p class="disclaimer">Attached source files are available in the Therayu app under Medical Reports.</p>',
    patientName: patientName,
  );
}
