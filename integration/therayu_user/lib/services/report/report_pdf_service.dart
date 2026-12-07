import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:therayu_user/models/assessment_model.dart';
import 'package:therayu_user/models/user_profile/doctor_diagnosis_model.dart';
import 'package:therayu_user/models/user_profile/treatment_plan_model.dart';
import 'package:therayu_user/models/user_profile/medical_report_model.dart';
import 'package:therayu_user/services/report/report_html.dart';
// Native renders HTML to a PDF and saves it; the web twin hands the report
// to the browser's own print-to-PDF. Same three functions either side.
import 'package:therayu_user/services/report/report_output.dart'
    if (dart.library.html) 'package:therayu_user/services/report/report_output_web.dart' as output;

/// Turns the standardised HTML report templates into a saveable PDF.
///
/// On mobile the platform's HTML renderer produces the PDF and the system save
/// dialog writes it to Downloads. On the web the browser's own print-to-PDF
/// does the same job — see `report_output_web.dart`.
class ReportPdfService {
  /// Loads the Therayu logo once and caches it as a data URI so every report
  /// header shows the brand icon.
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

  Future<void> printHtml(String html) async {
    await _ensureLogo();
    await output.printReport(html);
  }

  String _safe(String? name) => (name ?? 'patient')
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
      .toLowerCase();

  /// Build + share the patient's assessment report as a PDF.
  Future<void> shareAssessmentReport(
    AssessmentModel assessment, {
    String? patientName,
  }) async {
    final html = assessmentReportHtml(assessment, patientName: patientName);
    await shareHtml(html, 'assessment_report_${_safe(patientName)}.pdf');
  }

  /// Build + share a prescription (Rx) as a PDF.
  Future<void> sharePrescription(
    List<MedicineModel> medicines, {
    String? patientName,
    String? doctorName,
    String? doctorSpecialty,
  }) async {
    final html = prescriptionHtml(
      medicines,
      patientName: patientName,
      doctorName: doctorName,
      doctorSpecialty: doctorSpecialty,
    );
    await shareHtml(html, 'prescription_${_safe(patientName)}.pdf');
  }

  /// Build + share the consultation summary (diagnosis + plan + meds) as a PDF.
  Future<void> shareConsultationSummary(
    DoctorDiagnosisModel diagnosis, {
    TreatmentPlanModel? plan,
    String? patientName,
  }) async {
    final html = consultationSummaryHtml(
      diagnosis,
      plan: plan,
      patientName: patientName,
    );
    await shareHtml(html, 'consultation_summary_${_safe(patientName)}.pdf');
  }

  /// Build + share the diagnostic / lab reports listing as a PDF.
  Future<void> shareDiagnosticReports(
    List<MedicalReportModel> diagnostic,
    List<MedicalReportModel> clinicalTests, {
    String? patientName,
  }) async {
    final html = diagnosticReportsHtml(
      diagnostic,
      clinicalTests,
      patientName: patientName,
    );
    await shareHtml(html, 'diagnostic_reports_${_safe(patientName)}.pdf');
  }
}
