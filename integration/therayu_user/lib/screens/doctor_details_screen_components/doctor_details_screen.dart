import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_user/components/loading_state/loading_details_state.dart';
import 'package:therayu_user/components/loading_state/loading_dr_info_state.dart';
import 'package:therayu_user/components/overview/clinic_section.dart';
import 'package:therayu_user/components/overview/education_section.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/responses/doctor_profile_response_model.dart';
import 'package:therayu_user/utils/colors.dart';

class DoctorDetailsScreen extends StatelessWidget {
  final DoctorProfileResponseModel? doctor;
  final bool isLoading;
  const DoctorDetailsScreen({super.key, this.doctor, this.isLoading = true});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (isLoading) {
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: const Column(
            children: [
              LoadingDrInfoState(),
              SizedBox(height: 16),
              LoadingDetailsState(),
            ],
          ),
        ),
      );
    }

    if (doctor == null) {
      return Center(child: Text(t.doctorInfoUnavailable));
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDoctorInfoCard(
              t: t,
              patients: doctor!.patientCount,
              experience: doctor!.experience ?? 0,
              rating: doctor!.rating,
            ),
            const SizedBox(height: 16),
            if (doctor!.basicDetails.qualification.isNotEmpty)
              _buildAboutDoctor(t, doctor!.basicDetails.qualification),
            const SizedBox(height: 16),
            if (doctor!.clinics.isNotEmpty)
              ClinicSection(clinics: doctor!.clinics),
            EducationSection(educations: doctor!.education),
            if (doctor!.license != null)
              _buildLicenseSection(t, doctor!.license!),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorInfoCard({
    required AppLocalizations t,
    required int patients,
    required int experience,
    required double rating,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildDoctorInfoColumn(
              value: patients >= 150
                  ? '$patients'
                  : patients >= 100
                  ? '100+'
                  : patients >= 50
                  ? '50+'
                  : '$patients',
              label: t.statPatients,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), width: 2),
            _buildDoctorInfoColumn(
              value: t.statYears('$experience'),
              label: t.statExperience,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), width: 2),
            _buildDoctorInfoColumn(
              value: rating > 0 ? rating.toStringAsFixed(1) : t.ratingNew,
              label: t.statRating,
              showStar: rating > 0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorInfoColumn({
    required String value,
    required String label,
    bool showStar = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            if (showStar)
              SvgPicture.asset(
                "assets/icons/instructor_profile_icons/rating_star_filled.svg",
                height: 11,
                width: 11,
              ),
            if (showStar) const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(0xFF939393),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.32,
          ),
        ),
      ],
    );
  }

  Widget _buildLicenseSection(AppLocalizations t, LicenseModel license) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.licensingRegistration,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFAEBCD),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (license.qualification != null && license.qualification!.isNotEmpty)
                _licenseRow(t.licenseQualification, license.qualification!),
              if (license.licenseNumber != null && license.licenseNumber!.isNotEmpty)
                _licenseRow(t.licenseNumberLabel, license.licenseNumber!),
              if (license.issuingAuthority != null && license.issuingAuthority!.isNotEmpty)
                _licenseRow(t.licenseIssuedBy, license.issuingAuthority!),
              if (license.issueDate != null)
                _licenseRow(t.licenseIssueDate, _formatDate(license.issueDate!)),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _licenseRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(0xFF797373),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  Widget _buildAboutDoctor(AppLocalizations t, String about) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.aboutDoctor,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          about,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(0xFF797373),
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
