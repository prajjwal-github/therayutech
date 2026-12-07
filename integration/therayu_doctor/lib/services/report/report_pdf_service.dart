import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/models/clinical_notes_model.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/report/report_html.dart';
// Native renders HTML to a PDF and saves it; the web twin hands the report
// to the browser's own print-to-PDF. Same three functions either side.
import 'package:therayu_doctor/services/report/report_output.dart'
    if (dart.library.html) 'package:therayu_doctor/services/report/report_output_web.dart' as output;

/// Turns the standardised HTML report templates into a saveable PDF. Single
/// place that owns HTML→PDF so every report renders identically.
///
/// On mobile the platform's HTML renderer produces the PDF and the system save
/// dialog writes it to Downloads. On the web the browser's own print-to-PDF
/// does the same job — see `report_output_web.dart`.
class ReportPdfService {
  static bool _logoLoaded = false;
  Future<void> _ensureLogo() async {
    if (_logoLoaded) return;
    try {
      final bytes = await rootBundle.load('assets/images/therayu_logo.png');
      reportLogoDataUri =
          'data:image/png;base64,${base64Encode(bytes.buffer.asUint8List())}';
    } catch (_) {
      reportLogoDataUri = '';
    }
    _logoLoaded = true;
  }

  /// Storage key for the doctor's saved signature (base64 data URI).
  static const String signatureKey = 'doctor_signature';

  /// Load the doctor's saved signature so it stamps every generated report.
  /// Refreshed each call so a newly-saved signature applies immediately.
  Future<void> _ensureSignature() async {
    try {
      final v = await const FlutterSecureStorage().read(key: signatureKey);
      reportSignatureDataUri = (v != null && v.isNotEmpty) ? v : '';
    } catch (_) {
      reportSignatureDataUri = '';
    }
  }

  /// Ensure logo + signature globals are set BEFORE any HTML template is built.
  Future<void> _prepareAssets() async {
    await _ensureLogo();
    await _ensureSignature();
  }

  /// Render [html] to PDF bytes (A4) using the native HTML renderer.
  Future<Uint8List> htmlToPdf(String html, {String name = 'report'}) =>
      output.renderPdf(html, name: name);

  /// Render [html] and let the user save it as a PDF. This is a download, not
  /// a share: on mobile the system "Save to…" dialog defaults to Downloads,
  /// on the web the browser's print dialog offers "Save as PDF". Returns the
  /// saved path, or null if the user cancelled (mobile only — the browser
  /// doesn't tell us).
  Future<String?> shareHtml(String html, String filename) async {
    await _ensureLogo();
    return output.saveReport(html, filename);
  }

  /// Open the print preview (also offers Save as PDF).
  Future<void> printHtml(String html) async {
    await _ensureLogo();
    await output.printReport(html);
  }

  // ── High-level reports ────────────────────────────────────────────────
  /// Fetches the saved assessment for [appointmentId] and shares it as a PDF.
  /// Returns false if there's no assessment to export.
  Future<bool> shareAssessmentReport(
    int appointmentId, {
    String? patientName,
    String? patientAge,
    String? patientSex,
    String? doctorName,
    String? clinicName,
    String? dateText,
  }) async {
    final data = await AssessmentService().getAssessment(appointmentId);
    if (data == null) return false;
    await _prepareAssets();
    final html = assessmentReportHtml(
      data,
      patientName: patientName,
      patientAge: patientAge,
      patientSex: patientSex,
      doctorName: doctorName,
      clinicName: clinicName,
      dateText: dateText,
    );
    await shareHtml(html, 'assessment_report_${_safe(patientName)}.pdf');
    return true;
  }

  String _safe(String? name) => (name ?? 'patient')
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
      .toLowerCase();

  // ── Patient-profile reports (HTML, full data) ─────────────────────────
  Future<void> sharePatientSummary(PatientProfileModel p,
      {String? doctorName}) async {
    await _prepareAssets();
    await shareHtml(patientSummaryHtml(p, doctorName: doctorName),
        'patient_summary_${_safe(p.patientFullName)}.pdf');
  }

  Future<void> sharePatientAssessment(PatientProfileModel p,
      {String? doctorName}) async {
    await _prepareAssets();
    await shareHtml(patientAssessmentHtml(p, doctorName: doctorName),
        'assessment_${_safe(p.patientFullName)}.pdf');
  }

  Future<void> shareExercisePrescription(PatientProfileModel p,
      {String? doctorName}) async {
    await _prepareAssets();
    await shareHtml(exercisePrescriptionHtml(p, doctorName: doctorName),
        'prescription_${_safe(p.patientFullName)}.pdf');
  }

  Future<void> shareInvoice(PatientProfileModel p, {String? doctorName}) async {
    await _prepareAssets();
    await shareHtml(invoiceHtml(p, doctorName: doctorName),
        'invoice_${_safe(p.patientFullName)}.pdf');
  }

  Future<void> shareClinicalNotes(
    ClinicalNotesModel notes, {
    required String patientName,
    String? appointmentLabel,
    String? doctorName,
  }) async {
    await _prepareAssets();
    await shareHtml(
      clinicalNotesHtml(notes,
          patientName: patientName,
          appointmentLabel: appointmentLabel,
          doctorName: doctorName),
      'clinical_notes_${_safe(patientName)}.pdf',
    );
  }
}
