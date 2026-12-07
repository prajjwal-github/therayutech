import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/components/loading_state/loading_summary.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/user_profile/doctor_diagnosis_model.dart';
import 'package:therayu_user/models/user_profile/treatment_plan_model.dart';
import 'package:therayu_user/services/report/report_pdf_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/widgets/download_report_button.dart';

class UserProfileDoctorDiagnosisScreen extends StatelessWidget {
  final bool isLoading;
  final DoctorDiagnosisModel? doctorDiagnosis;

  /// Passed through so the Consultation Summary PDF includes the full
  /// treatment plan (exercises, sessions, meds), not just the diagnosis.
  final TreatmentPlanModel? treatmentPlan;
  final String? patientName;

  const UserProfileDoctorDiagnosisScreen({
    super.key,
    this.isLoading = true,
    required this.doctorDiagnosis,
    this.treatmentPlan,
    this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (isLoading) {
      return SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              _buildCommonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _loadingDoctorInfoSection(),
                    const SizedBox(height: 16),
                    Container(
                      height: 20,
                      width: 160,
                      decoration: BoxDecoration(
                        color: const Color(inactiveColor).withAlpha(40),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LoadingSummary(count: 5),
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
                    _loadingMedicinesSection()
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCommonCard(child: _loadingDoctorInfoSection()),
            ],
          ),
        ),
      );
    }
    if (doctorDiagnosis == null) {
      return AppEmpty(
        icon: Icons.medical_information_outlined,
        title: t.diagNoTitle,
        subtitle: t.diagNoBody,
      );
    }
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            DownloadReportButton(
              label: t.downloadConsultationSummary,
              onDownload: () => ReportPdfService().shareConsultationSummary(
                doctorDiagnosis!,
                plan: treatmentPlan,
                patientName: patientName,
              ),
            ),
            if (doctorDiagnosis!.prescribedMedicines.isNotEmpty) ...[
              const SizedBox(height: 10),
              DownloadReportButton(
                label: t.downloadPrescription,
                onDownload: () => ReportPdfService().sharePrescription(
                  doctorDiagnosis!.prescribedMedicines,
                  patientName: patientName,
                  doctorName: doctorDiagnosis!.doctor.doctorName,
                  doctorSpecialty: doctorDiagnosis!.doctor.speciality,
                ),
              ),
            ],
            const SizedBox(height: 12),
            _buildCommonCard(
              child: Column(
                children: [
                  _buildDoctorProfileSection(
                    isLoading: isLoading,
                    doctor: doctorDiagnosis!.doctor,
                  ),
                  // Name the assessment performed and the routine it produced.
                  if ((doctorDiagnosis!.assessmentType ?? '').isNotEmpty ||
                      (doctorDiagnosis!.planName ?? '').isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildAssessmentNameSection(
                      assessmentType: doctorDiagnosis!.assessmentType,
                      planName: doctorDiagnosis!.planName,
                    ),
                  ],
                  const SizedBox(height: 16),
                  _buildDoctorDiagnosisDetails(
                    t: t,
                    isLoading: isLoading,
                    diagnosisSummary: doctorDiagnosis!.diagnosisSummary,
                  ),
                  const SizedBox(height: 16),
                  _buildPrescribedMedicinesSection(
                    t: t,
                    isLoading: isLoading,
                    prescribedMedicines: doctorDiagnosis!.prescribedMedicines,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorProfileSection({
    required bool isLoading,
    required DoctorWithIdNameModel? doctor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(radius: 22),
        const SizedBox(width: 12),
        // Expanded so a long, comma-separated speciality wraps/ellipsizes
        // instead of overflowing the row off-screen.
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doctor!.doctorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.32,
                ),
              ),
              Text(
                doctor.speciality,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(0xFF5A5A5A),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.32,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Shows what the doctor actually did — the assessment name and the exercise
  /// routine it produced — so entries aren't unlabelled.
  Widget _buildAssessmentNameSection({
    String? assessmentType,
    String? planName,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD9EBEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((assessmentType ?? '').isNotEmpty)
            Row(
              children: [
                const Icon(Icons.assignment_outlined,
                    size: 18, color: Color(0xFF239CAE)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    assessmentType!,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF0A3547),
                    ),
                  ),
                ),
              ],
            ),
          if ((planName ?? '').isNotEmpty) ...[
            if ((assessmentType ?? '').isNotEmpty) const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.fitness_center,
                    size: 18, color: Color(0xFF239CAE)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    planName!,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 13,
                      color: Color(0xFF4A6572),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDoctorDiagnosisDetails({
    required AppLocalizations t,
    required bool isLoading,
    required DiagnosisSummaryModel diagnosisSummary,
  }) {
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/clipboard_article_icon.svg',
              height: 20,
              width: 16,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.diagnosisSummary,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Column(
          spacing: 4,
          children: [
            // Only render rows that actually carry a value — the backend
            // doesn't send probable-cause, and duration is 0 when unset.
            if (diagnosisSummary.condition.trim().isNotEmpty)
              _buildDiagnosisSummaryRow(
                title: t.diagCondition,
                subTitle: diagnosisSummary.condition,
              ),
            if (diagnosisSummary.affectedArea.trim().isNotEmpty)
              _buildDiagnosisSummaryRow(
                title: t.diagAffectedArea,
                subTitle: diagnosisSummary.affectedArea,
              ),
            if (diagnosisSummary.severity.trim().isNotEmpty)
              _buildDiagnosisSummaryRow(
                title: t.diagSeverity,
                subTitle: diagnosisSummary.severity,
              ),
            if (diagnosisSummary.duration > 0)
              _buildDiagnosisSummaryRow(
                title: t.labelDuration,
                subTitle: t.durationMonths('${diagnosisSummary.duration}'),
              ),
            if (diagnosisSummary.probableCause.trim().isNotEmpty)
              _buildDiagnosisSummaryRow(
                title: t.diagProbableCause,
                subTitle: diagnosisSummary.probableCause,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDiagnosisSummaryRow({
    required String title,
    required String subTitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title : ',
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(0xFF797373),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        Expanded(
          child: Text(
            subTitle,
            maxLines: 2,
            overflow: TextOverflow.fade,
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(primaryColor),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrescribedMedicinesSection({
    required AppLocalizations t,
    required bool isLoading,
    required List<MedicineModel> prescribedMedicines,
  }) {
    // No medicines to show → don't render a dangling header.
    if (prescribedMedicines.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/article_with_link_icon.svg',
              height: 22,
              width: 20,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.prescribedMedicines,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: prescribedMedicines.length,
          itemBuilder: (_, index) {
            final medicine = prescribedMedicines[index];
            return _buildMedicineCard(
              name: medicine.name,
              detail: [
                if (medicine.dosage.trim().isNotEmpty) medicine.dosage.trim(),
                medicine.frequencyLabel,
                if (medicine.xDays > 0) t.daysCount('${medicine.xDays}'),
              ].join(' · '),
            );
          },
          separatorBuilder: (_, _) {
            return const SizedBox(height: 8);
          },
        ),
      ],
    );
  }

  Widget _buildMedicineCard({
    required String name,
    required String detail,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset("assets/images/medicine_image.png"),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(primaryColor),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.32,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(0xFF797373),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommonCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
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

  Widget _loadingMedicinesSection() {
    return ListView.separated(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (_, _) {
        return Container(
          height: 56,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: const Color(inactiveColor).withAlpha(40),
          ),
        );
      },
      separatorBuilder: (_, _) {
        return const SizedBox(height: 8);
      },
      itemCount: 2,
    );
  }

  Widget _loadingDoctorInfoSection() {
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: const Color(inactiveColor).withAlpha(40),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 16,
              width: 160,
              decoration: BoxDecoration(
                color: const Color(inactiveColor).withAlpha(40),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 13,
              width: 240,
              decoration: BoxDecoration(
                color: const Color(inactiveColor).withAlpha(40),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
