import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/components/loading_state/loading_summary.dart';
import 'package:therayu_user/models/user_profile/medical_report_model.dart';
import 'package:therayu_user/screens/assessment_screen.dart';
import 'package:therayu_user/screens/documents_screen.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/services/file_download_service.dart';
import 'package:therayu_user/services/report/report_pdf_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/widgets/download_report_button.dart';
import 'package:url_launcher/url_launcher.dart';

class UserProfileMedicalReportsScreen extends StatelessWidget {
  final bool isLoading;
  final List<MedicalReportModel>? diagnosticReports;
  final List<MedicalReportModel>? clinicalTests;
  final String? patientName;
  const UserProfileMedicalReportsScreen({
    super.key,
    this.isLoading = true,
    required this.diagnosticReports,
    required this.clinicalTests,
    this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              _buildCommonCard(child: LoadingSummary(count: 4)),
              const SizedBox(height: 8),
              _buildCommonCard(child: LoadingSummary(count: 4)),
              const SizedBox(height: 16),
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              _buildCommonCard(child: LoadingSummary(count: 4)),
            ],
          ),
        ),
      );
    }

    final hasDiagnostic = diagnosticReports != null && diagnosticReports!.isNotEmpty;
    final hasClinical = clinicalTests != null && clinicalTests!.isNotEmpty;
    final t = AppLocalizations.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasDiagnostic || hasClinical) ...[
              DownloadReportButton(
                label: t.reportsDownloadSummary,
                onDownload: () => ReportPdfService().shareDiagnosticReports(
                  diagnosticReports ?? const [],
                  clinicalTests ?? const [],
                  patientName: patientName,
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Documents shared with / by the patient's doctors live here too.
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DocumentsScreen()),
              ),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(secondaryColor).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(secondaryColor).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.folder_shared_outlined,
                        color: Color(secondaryColor)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Documents',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Full clinical assessments (chief complaints, pain, ROM, posture,
            // personal & previous history) live in the assessment view.
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AssessmentScreen()),
              ),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(primaryColor).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(primaryColor).withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.assignment_outlined, color: Color(primaryColor)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Assessments & Previous History',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (hasDiagnostic) _buildDiagnosticReportSection(t),
            if (hasDiagnostic && hasClinical) const SizedBox(height: 16),
            if (hasClinical) _buildClinicalTestSection(t),
            if (!hasDiagnostic && !hasClinical)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Center(
                  child: Text(t.reportsNone,
                      style: const TextStyle(color: Colors.grey)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticReportSection(AppLocalizations t) {
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/diagnostic_report_icon.svg',
              height: 20,
              width: 16,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.reportsDiagnostic,
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ListView.separated(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (_, index) {
            final report = diagnosticReports![index];
            return _buildCommonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMedicalReportRow(key: t.reportFieldType, value: report.type.isNotEmpty ? report.type : 'Report'),
                  _buildMedicalReportRow(key: t.reportFieldReportedBy, value: report.reportedBy),
                  _buildMedicalReportRow(key: t.reportFieldDate, value: report.date != null ? DateFormat('dd MMM yyyy').format(report.date!) : 'N/A'),
                  _buildFileRow(
                    t: t,
                    url: report.file,
                    reportType: report.type,
                    reportedBy: report.reportedBy,
                    dateLabel: report.date != null ? DateFormat('dd MMM yyyy').format(report.date!) : null,
                    category: report.documentCategory,
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (_, _) {
            return const SizedBox(height: 8);
          },
          itemCount: diagnosticReports!.length,
        ),
      ],
    );
  }

  Widget _buildClinicalTestSection(AppLocalizations t) {
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/clinical_test_icon.svg',
              height: 20,
              width: 16,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.reportsClinical,
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ListView.separated(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (_, index) {
            final report = clinicalTests![index];
            return _buildCommonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMedicalReportRow(key: t.reportFieldType, value: report.type.isNotEmpty ? report.type : 'Report'),
                  _buildMedicalReportRow(key: t.reportFieldReportedBy, value: report.reportedBy),
                  _buildMedicalReportRow(key: t.reportFieldDate, value: report.date != null ? DateFormat('dd MMM yyyy').format(report.date!) : 'N/A'),
                  _buildFileRow(
                    t: t,
                    url: report.file,
                    reportType: report.type,
                    reportedBy: report.reportedBy,
                    dateLabel: report.date != null ? DateFormat('dd MMM yyyy').format(report.date!) : null,
                    category: report.documentCategory,
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (_, _) {
            return const SizedBox(height: 8);
          },
          itemCount: clinicalTests!.length,
        ),
      ],
    );
  }

  Widget _buildFileRow({
    required AppLocalizations t,
    String? url,
    String? reportType,
    String? reportedBy,
    String? dateLabel,
    String? category,
  }) {
    if (url == null || url.isEmpty) {
      // Assessment entries have no uploaded file — their content is the
      // assessment itself, so offer to open the full assessment view.
      if ((category ?? '').toUpperCase() == 'ASSESSMENT') {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4.0),
          child: Row(
            children: [
              Text('${t.reportFieldFile} : ',
                  style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    color: Color(0xFF797373),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  )),
              Builder(
                builder: (context) => GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AssessmentScreen()),
                  ),
                  child: const Text(
                    'View Assessment',
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      color: Color(activeColor),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return _buildMedicalReportRow(key: 'File', value: 'Not available');
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '${t.reportFieldFile} : ',
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              color: Color(0xFF797373),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () async {
                final uri = Uri.tryParse(url);
                if (uri != null && await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Text(
                t.actionViewDocument,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  color: const Color(activeColor),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () async {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(t.reportDownloading), duration: const Duration(seconds: 1)),
                );
                try {
                  final saved = await FileDownloadService.download(
                    url,
                    suggestedName: (reportType != null && reportType.isNotEmpty)
                        ? reportType
                        : 'report',
                  );
                  if (ctx.mounted && saved != null) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(t.reportSaved)),
                    );
                  }
                } catch (_) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(t.reportDownloadFailed)),
                    );
                  }
                }
              },
              child: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.download_rounded, size: 18, color: Color(activeColor)),
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              final subject = Uri.encodeComponent(
                  'Medical Report${reportType != null && reportType.isNotEmpty ? " - $reportType" : ""}');
              final body = Uri.encodeComponent(
                [
                  if (reportType != null && reportType.isNotEmpty)
                    'Report Type: $reportType',
                  if (reportedBy != null && reportedBy.isNotEmpty)
                    'Reported By: $reportedBy',
                  if (dateLabel != null && dateLabel.isNotEmpty && dateLabel != 'N/A')
                    'Date: $dateLabel',
                  '',
                  'Document Link: $url',
                ].join('\n'),
              );
              final mailUri = Uri.parse('mailto:?subject=$subject&body=$body');
              if (await canLaunchUrl(mailUri)) {
                await launchUrl(mailUri);
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(
                Icons.email_outlined,
                size: 18,
                color: const Color(activeColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalReportRow({
    required String key,
    required String? value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$key : ",
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(0xFF797373),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
            TextSpan(
              text: "$value",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: valueColor ?? Color(primaryColor),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommonCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(25),
          ),
        ],
      ),
      child: child,
    );
  }
}
