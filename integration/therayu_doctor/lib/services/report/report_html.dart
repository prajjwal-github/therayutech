/// Professional, standardised HTML report templates for the Therayu Doctor app.
///
/// These produce a clean clinical-document layout (letterhead, patient bar,
/// titled sections, key/value rows) that [ReportPdfService] converts to PDF.
/// Empty values are skipped so the output always reads like a finished report,
/// never a form with blanks.
library;

import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/doctor_app/models/clinical_notes_model.dart';

// ── Brand ────────────────────────────────────────────────────────────────
const String _brandTeal = '#3FA5B1';
const String _ink = '#0A3547';
const String _muted = '#6B7280';
const String _line = '#E2E8F0';

/// Base64 `data:` URI of the Therayu logo, set by ReportPdfService before a
/// report is built. Empty until loaded — the header falls back to text only.
String reportLogoDataUri = '';

/// The doctor's saved signature image as a data URI (set from secure storage
/// before generating a report). Empty = fall back to a text signature line.
String reportSignatureDataUri = '';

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

String _list(Object? v) {
  if (v is List) return v.map((e) => e.toString()).where((e) => e.isNotEmpty).join(', ');
  return v?.toString() ?? '';
}

String _yesNo(Object? v) {
  if (v == null) return '';
  if (v is bool) return v ? 'Yes' : 'No';
  final s = v.toString().toLowerCase();
  if (s == 'true' || s == 'present' || s == 'yes') return 'Yes';
  if (s == 'false' || s == 'absent' || s == 'no') return 'No';
  return v.toString();
}

/// One label/value row. Returns '' when the value is empty so it's omitted.
String row(String label, Object? value, {bool yesNo = false}) {
  final v = yesNo ? _yesNo(value) : (value is List ? _list(value) : value?.toString());
  if (_empty(v)) return '';
  return '''
  <tr>
    <td class="k">${_esc(label)}</td>
    <td class="v">${_esc(v)}</td>
  </tr>''';
}

/// A titled section containing the given rows. Returns '' if no rows survived.
String section(String title, List<String> rows) {
  final body = rows.where((r) => r.trim().isNotEmpty).join('\n');
  if (body.trim().isEmpty) return '';
  return '''
  <div class="section">
    <div class="section-title">${_esc(title)}</div>
    <table class="kv">$body</table>
  </div>''';
}

/// Wraps section HTML in a full A4 clinical document with letterhead + footer.
String document({
  required String reportTitle,
  required String body,
  String? patientName,
  String? patientAge,
  String? patientSex,
  String? doctorName,
  String? clinicName,
  String? dateText,
  String? referenceNo,
}) {
  String meta(String label, String? value) =>
      _empty(value) ? '' : '<div><span>${_esc(label)}</span>${_esc(value)}</div>';

  final printedOn = dateText ?? _today();

  return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; }
  body { font-family: Helvetica, Arial, sans-serif; color: $_ink; margin: 0; padding: 0; font-size: 12px; }
  .page { padding: 28px 30px; }
  .head { display: flex; justify-content: space-between; align-items: center;
          border-bottom: 3px solid $_brandTeal; padding-bottom: 12px; }
  .brandwrap { display: flex; align-items: center; gap: 10px; }
  .brandwrap img { width: 42px; height: 42px; object-fit: contain; }
  .brand { font-size: 24px; font-weight: 800; color: $_brandTeal; letter-spacing: .5px; line-height: 1.1; }
  .brand small { display:block; font-size: 10px; font-weight: 500; color: $_muted; letter-spacing: 2px; }
  .clinic { text-align: right; font-size: 11px; color: $_muted; max-width: 240px; }
  .title { text-align: center; font-size: 16px; font-weight: 700; color: $_ink;
           margin: 16px 0 4px; text-transform: uppercase; letter-spacing: 1px; }
  .title-rule { height:2px; width:60px; background:$_brandTeal; margin: 0 auto 14px; }
  .patient { display: flex; flex-wrap: wrap; gap: 6px 26px; background: #F1F8F9;
             border: 1px solid $_line; border-radius: 8px; padding: 10px 14px; margin-bottom: 16px; }
  .patient div { font-size: 12px; }
  .patient span { color: $_muted; margin-right: 6px; }
  .section { margin-bottom: 14px; page-break-inside: avoid; }
  .section-title { font-size: 12px; font-weight: 700; color: #fff; background: $_brandTeal;
                   padding: 5px 10px; border-radius: 4px; text-transform: uppercase; letter-spacing: .5px; }
  table.kv { width: 100%; border-collapse: collapse; margin-top: 6px; }
  table.kv td { padding: 5px 10px; border-bottom: 1px solid $_line; vertical-align: top; }
  td.k { width: 38%; color: $_muted; font-weight: 600; }
  td.v { width: 62%; color: $_ink; }
  table.grid { width: 100%; border-collapse: collapse; margin-top: 6px; }
  table.grid th { background: #F1F8F9; color: $_ink; font-size: 11px; text-align: left;
                  padding: 6px 10px; border-bottom: 2px solid $_brandTeal; }
  table.grid td { padding: 6px 10px; border-bottom: 1px solid $_line; font-size: 11px; }
  .foot { margin-top: 28px; border-top: 1px solid $_line; padding-top: 10px;
          display: flex; justify-content: space-between; font-size: 10px; color: $_muted; }
  .sign { margin-top: 40px; text-align: right; }
  .sign .line { display:inline-block; border-top: 1px solid $_ink; padding-top: 4px;
                min-width: 200px; font-size: 11px; color: $_ink; font-weight: 600; }
  .disclaimer { font-size: 9px; color: $_muted; margin-top: 6px; }
</style>
</head>
<body>
  <div class="page">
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
      ${meta('Age', patientAge)}
      ${meta('Sex', patientSex)}
      ${meta('Ref No', referenceNo)}
      ${meta('Date', printedOn)}
      ${meta('Consultant', doctorName)}
    </div>

    $body

    <div class="sign">
      ${reportSignatureDataUri.isEmpty ? '' : '<div><img src="$reportSignatureDataUri" style="height:48px;object-fit:contain;margin-bottom:2px;" alt="Signature"/></div>'}
      <div class="line">${_empty(doctorName) ? 'Consultant Signature' : _esc(doctorName)}</div>
      ${reportSignatureDataUri.isEmpty ? '' : '<div style="font-size:9px;color:$_muted;margin-top:3px;">Digitally signed • $printedOn</div>'}
    </div>

    <div class="foot">
      <div>Generated by Therayu • $printedOn</div>
      <div>This is a computer-generated report.</div>
    </div>
    <div class="disclaimer">
      This report is confidential and intended solely for the named patient and their care team.
    </div>
  </div>
</body>
</html>''';
}

String _today() {
  final n = DateTime.now();
  const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${n.day} ${m[n.month - 1]} ${n.year}';
}

// ── Assessment report ──────────────────────────────────────────────────────
/// Builds a full physiotherapy/clinical assessment report from the raw
/// `getAssessment` response map (chief complaint, physio, neuro, community,
/// ayurvedic, personal history, diagnosis).
String assessmentReportHtml(
  Map<String, dynamic> a, {
  String? patientName,
  String? patientAge,
  String? patientSex,
  String? doctorName,
  String? clinicName,
  String? dateText,
}) {
  final physio = (a['physiotherapy'] as Map?)?.cast<String, dynamic>() ?? const {};
  final neuro = (a['neurological'] as Map?)?.cast<String, dynamic>() ?? const {};
  final comm = (a['community'] as Map?)?.cast<String, dynamic>() ?? const {};
  final ayur = (a['ayurvedic'] as Map?)?.cast<String, dynamic>() ?? const {};
  final ph = (a['personalHistory'] as Map?)?.cast<String, dynamic>() ?? const {};

  final sections = <String>[
    section('Chief Complaint', [
      row('Complaint', a['chiefComplaint']),
      row('Duration', a['chiefComplaintDuration']),
      row('Onset', a['chiefComplaintOnset']),
      row('Severity (0-10)', a['chiefComplaintSeverity']),
      row('Other Complaints', a['otherComplaints']),
      row('History of Present Illness', a['historyOfPresentIllness']),
    ]),
    section('Pain Assessment (VAS)', [
      row('Pain at Rest', physio['VASAtRest']),
      row('Pain on Activity', physio['VASOnActivity']),
      row('Onset', physio['VASOnset']),
      row('Precipitating Factor', physio['VASPrecipitatingFactor']),
      row('Quality of Pain', physio['VASQualityOfPain']),
      row('Site of Pain', physio['VASSiteOfPain']),
      row('Temporal Variation', physio['VASTemporalVariation']),
    ]),
    section('General Examination', [
      row('Built', physio['built']),
      row('Nutrition', physio['nutrition']),
      row('Swelling', physio['swelling']),
      row('Facial Expression', physio['facialExpression']),
      row('Condition of Skin', physio['conditionOfSkin']),
      row('Decubitus', physio['decubitus']),
      row('Redness', physio['redness'], yesNo: true),
      row('Cyanosis', physio['cyanosis'], yesNo: true),
      row('Joint Stiffness', physio['jointStiffness'], yesNo: true),
      row('Joint Stiffness Detail', physio['jointStiffnessDescription']),
    ]),
    section('Range of Motion & Posture', [
      row('Site (ROM)', physio['ROMSiteOfPain']),
      row('Affected ROM', physio['affectedROM']),
      row('Compared ROM', physio['comparedROM']),
      row('Anterior View', physio['anteriorView']),
      row('Lateral View', physio['lateralView']),
      row('Posterior View', physio['posteriorView']),
      row('Gait Assessment', physio['gaitAssessment']),
    ]),
    section('Neurological Examination', [
      row('GCS', neuro['gcs']),
      row('IQ', neuro['iq']),
      row('Memory', neuro['memory']),
      row('Speech', neuro['speech']),
      row('Emotional Status', neuro['emotionalStatus'], yesNo: true),
      row('Delusion', neuro['delusion'], yesNo: true),
      row('Hallucination', neuro['halucination'], yesNo: true),
      row('Redness', neuro['redness'], yesNo: true),
      row('Tremors', neuro['tremors']),
      row('Upper Limb Synergy', neuro['upperLimb']),
      row('Lower Limb Synergy', neuro['lowerLimb']),
      row('Balance Test', neuro['balanceTest']),
    ]),
    section('Obstetric / Postnatal (Community)', [
      row('Obstetric Score (G/L/P/A)',
          '${comm['gScore'] ?? '-'} / ${comm['lScore'] ?? '-'} / ${comm['pScore'] ?? '-'} / ${comm['aScore'] ?? '-'}'),
      row('Previous Pregnancy', comm['previousPregnancy']),
      row('Marital Status', comm['maritalStatus']),
      row('Duration of Marriage (yrs)', comm['durationOfMarriageInYrs']),
      row('Consanguinity', comm['consanguinity']),
      row('Menstrual History', comm['menstrualHistory']),
      row('LMP', comm['lmp']),
      row('EDD', comm['edd']),
    ]),
    section('Ayurvedic Examination', [
      row('Nadi Gati', ayur['nadiGati']),
      row('Mutra Pariksha (Colour)', ayur['mutraParikshaColor']),
      row('Jihva Pariksha', ayur['jihvaPariksha']),
      row('Skin Texture', ayur['skinTexture']),
      row('Dosha Imbalance', ayur['doshaImbalance']),
      row('Gait', ayur['gait']),
      row('Built', ayur['builds']),
      row('Mood', ayur['mood']),
      row('Mental Clarity', ayur['mentalClarity']),
      row('Diet', ayur['diet']),
    ]),
    section('Past & Personal History', [
      row('Medical Conditions', ph['medicalConditions']),
      row('Medical Since', ph['medicalSince']),
      row('Surgical Procedures', ph['surgicalProcedures']),
      row('Surgical Since', ph['surgicalSince']),
      row('Current Medications', ph['currentMedications']),
      row('Additional Medications', ph['additionalMedications']),
      row('Drug Allergies', ph['drugAllergies']),
    ]),
    section('Diagnosis', [
      row('Confirmatory Diagnosis', a['confirmatoryDiagnosis']),
    ]),
  ];

  final body = sections.where((s) => s.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Assessment Report',
    body: body.isEmpty
        ? '<p style="color:$_muted">No assessment data recorded.</p>'
        : body,
    patientName: patientName,
    patientAge: patientAge,
    patientSex: patientSex,
    doctorName: doctorName,
    clinicName: clinicName,
    dateText: dateText,
  );
}

// ── Shared table helper ─────────────────────────────────────────────────────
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

String _money(num? v) => v == null ? '' : 'Rs. ${v.toStringAsFixed(0)}';

String _dateOf(DateTime? d) {
  if (d == null) return '';
  const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

// ── Patient summary report ──────────────────────────────────────────────────
String patientSummaryHtml(PatientProfileModel p, {String? doctorName}) {
  final body = [
    section('Presenting Complaints', [
      row('Chief Complaints', p.chiefComplaints),
      row('Other Complaints', p.otherComplaints),
      row('Functional Limitation', p.functionalLimitation),
    ]),
    section('Past & Personal History', [
      row('Medical Conditions', p.medicalConditions),
      row('Medical Since', p.medicalSince),
      row('Surgical Procedures', p.surgicalProcedures),
      row('Surgical Since', p.surgicalSince),
      row('Past Surgery', p.pastSurgeryName),
      row('Family History', p.familyDisease),
      row('Allergies', p.allergies),
      row('Lifestyle Factors', p.lifestyleFactors),
      row('Occupation', p.occupation),
    ]),
    section('Treatment Plan', [
      row('Treatment Goal', p.treatmentGoal),
      row('Timeline', p.treatmentTimeline),
    ]),
  ].where((s) => s.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Patient Summary',
    body: body.isEmpty ? '<p>No summary data.</p>' : body,
    patientName: p.patientFullName,
    patientAge: p.age?.toString(),
    patientSex: p.gender,
    doctorName: doctorName,
    dateText: _dateOf(p.lastVisit),
  );
}

// ── Patient assessment overview ─────────────────────────────────────────────
String patientAssessmentHtml(PatientProfileModel p, {String? doctorName}) {
  final body = [
    section('Chief Complaint', [
      row('Chief Complaints', p.chiefComplaints),
      row('Other Complaints', p.otherComplaints),
    ]),
    section('Pain & Examination', [
      row('Site of Pain (ROM)', p.romSiteOfPain),
      row('Pain Level (0-10)', p.painLevel),
      row('Pain Characteristics', p.painCharacteristics),
      row('Functional Limitation', p.functionalLimitation),
      row('Special Test Findings', p.specialTestFindings),
    ]),
    section('Past & Personal History', [
      row('Medical Conditions', p.medicalConditions),
      row('Medical Since', p.medicalSince),
      row('Surgical Procedures', p.surgicalProcedures),
      row('Surgical Since', p.surgicalSince),
      row('Current Medications', p.currentMedications),
      row('Additional Medications', p.additionalMedications),
      row('Drug Allergies', p.drugAllergies),
    ]),
    section('Treatment Plan', [
      row('Treatment Goal', p.treatmentGoal),
      row('Timeline', p.treatmentTimeline),
    ]),
  ].where((s) => s.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Assessment Report',
    body: body.isEmpty ? '<p>No assessment data.</p>' : body,
    patientName: p.patientFullName,
    patientAge: p.age?.toString(),
    patientSex: p.gender,
    doctorName: doctorName,
    dateText: _dateOf(p.lastVisit),
  );
}

// ── Exercise prescription ───────────────────────────────────────────────────
String exercisePrescriptionHtml(PatientProfileModel p, {String? doctorName}) {
  // Most recent appointment that has exercises / diet / lifestyle.
  AppointmentModel? appt;
  for (final a in p.appointments) {
    if (a.exercises.isNotEmpty ||
        (a.diet?.isNotEmpty ?? false) ||
        (a.lifestyle?.isNotEmpty ?? false)) {
      appt = a;
      break;
    }
  }
  final blocks = <String>[];
  if (appt != null && appt.exercises.isNotEmpty) {
    blocks.add(tableBlock(
      'Prescribed Exercises',
      const ['Exercise', 'Duration', 'Reps'],
      appt.exercises
          .map((e) => [
                e.exerciseName,
                e.duration != null ? '${e.duration} min' : '-',
                e.reps?.toString() ?? '-',
              ])
          .toList(),
    ));
  }
  blocks.add(section('Advice', [
    row('Diet', appt?.diet),
    row('Lifestyle', appt?.lifestyle),
    row('Current Medications', p.currentMedications),
    row('Additional Medications', p.additionalMedications),
    row('Drug Allergies', p.drugAllergies),
  ]));
  final body = blocks.where((b) => b.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Exercise Prescription',
    body: body.isEmpty ? '<p>No prescription recorded.</p>' : body,
    patientName: p.patientFullName,
    patientAge: p.age?.toString(),
    patientSex: p.gender,
    doctorName: doctorName,
    dateText: _dateOf(appt?.appointmentDateTime ?? p.lastVisit),
  );
}

// ── Invoice ─────────────────────────────────────────────────────────────────
String invoiceHtml(PatientProfileModel p, {String? doctorName}) {
  final s = p.paymentSummary;
  final blocks = <String>[
    section('Billing Summary', [
      row('Total Amount', _money(s?.totalAmount)),
      row('Paid', _money(s?.totalPaidAmount)),
      row('Pending', _money(s?.totalPendingAmount)),
      row('Total Appointments', s?.totalAppointments),
      row('Paid Transactions', s?.totalPaidTransactions),
      row('Pending Transactions', s?.totalPendingTransactions),
      row('Last Payment', _dateOf(s?.lastPaymentDate)),
    ]),
    tableBlock(
      'Payment History',
      const ['Date', 'Amount', 'Status', 'Method'],
      p.paymentHistory
          .map((h) => [
                _dateOf(h.transactionDate),
                _money(h.amount),
                h.paymentStatus,
                h.paymentMethod,
              ])
          .toList(),
    ),
  ];
  final body = blocks.where((b) => b.trim().isNotEmpty).join('\n');
  return document(
    reportTitle: 'Invoice',
    body: body.isEmpty ? '<p>No billing records.</p>' : body,
    patientName: p.patientFullName,
    doctorName: doctorName,
  );
}

// ── Clinical session notes ──────────────────────────────────────────────────
String clinicalNotesHtml(
  ClinicalNotesModel notes, {
  required String patientName,
  String? appointmentLabel,
  String? doctorName,
}) {
  final body = section('Session Notes', [
    row('Session', appointmentLabel),
    row('Notes', notes.comment),
    row('Recommended Exercises', notes.recommendedExercises),
    row('Recommended Tests', notes.recommendedTests),
  ]);
  return document(
    reportTitle: 'Clinical Session Notes',
    body: body.isEmpty ? '<p>No notes recorded.</p>' : body,
    patientName: patientName,
    doctorName: doctorName,
    dateText: _dateOf(notes.createdDateTimeStamp),
    referenceNo: notes.reportId > 0 ? 'CN-${notes.reportId}' : null,
  );
}
