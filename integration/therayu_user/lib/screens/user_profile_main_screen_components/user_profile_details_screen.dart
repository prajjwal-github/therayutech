import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/components/loading_state/loading_dr_info_state.dart';
import 'package:therayu_user/components/loading_state/loading_summary.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/user_profile/personal_profile_model.dart';
import 'package:therayu_user/screens/assessment_screen.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class UserProfileDetailsScreen extends StatelessWidget {
  final PersonalProfileModel? personalProfile;
  final bool isLoading;
  const UserProfileDetailsScreen({
    super.key,
    required this.personalProfile,
    this.isLoading = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (isLoading) {
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LoadingDrInfoState(),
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
              _buildCommonCard(child: LoadingSummary(count: 5)),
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
              ListView.separated(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 3,
                itemBuilder: (_, _) {
                  return _buildCommonCard(child: LoadingSummary(count: 2));
                },
                separatorBuilder: (_, _) {
                  return const SizedBox(height: 8);
                },
              ),
            ],
          ),
        ),
      );
    }

    if (personalProfile == null) {
      return Center(child: Text(t.noUserData));
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserInfoCard(
              t: t,
              noOfVisit: personalProfile!.visitsDone ?? 0,
              lastVisit: personalProfile!.lastVisit ?? DateTime(2025),
              rating: personalProfile!.healthRating ?? 0,
            ),
            const SizedBox(height: 12),
            _buildMetricsCard(
              t: t,
              age: personalProfile!.age,
              heightCm: personalProfile!.heightCm,
              weightKg: personalProfile!.weightKg,
              bmi: personalProfile!.bmi,
            ),
            const SizedBox(height: 16),
            if (personalProfile!.healthSummary != null)
              _buildHealthSummarySection(
                t: t,
                healthSummary: personalProfile!.healthSummary!,
              ),
            if (personalProfile!.healthSummary != null)
              const SizedBox(height: 16),
            _buildPreviousReportsSection(
              t: t,
              previousReports: personalProfile!.reports ?? [],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoCard({
    required AppLocalizations t,
    required int noOfVisit,
    required DateTime lastVisit,
    required double rating,
  }) {
    return _buildCommonCard(
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildUserInfoColumn(
              value: noOfVisit >= 150
                  ? '$noOfVisit'
                  : noOfVisit >= 100
                  ? '100+'
                  : noOfVisit >= 50
                  ? '50+'
                  : '$noOfVisit',
              label: t.statVisitsDone,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), thickness: 2),
            _buildUserInfoColumn(
              value: DateFormat('dd MMM yyyy').format(lastVisit),
              label: t.statLastVisit,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), thickness: 2),
            _buildUserInfoColumn(
              value: '$rating',
              label: t.statHealthRating,
              showStar: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoColumn({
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

  Widget _buildMetricsCard({
    required AppLocalizations t,
    required int? age,
    required int? heightCm,
    required int? weightKg,
    required double? bmi,
  }) {
    return _buildCommonCard(
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildUserInfoColumn(
              value: age != null ? t.ageYrs('$age') : '--',
              label: t.labelAge,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), thickness: 2),
            _buildUserInfoColumn(
              value: heightCm != null ? '$heightCm cm' : '--',
              label: t.labelHeight,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), thickness: 2),
            _buildUserInfoColumn(
              value: weightKg != null ? '$weightKg kg' : '--',
              label: t.labelWeight,
            ),
            const VerticalDivider(color: Color(0xFFD9D9D9), thickness: 2),
            _buildUserInfoColumn(
              value: bmi != null ? bmi.toStringAsFixed(1) : '--',
              label: t.labelBmi,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthSummarySection({
    required AppLocalizations t,
    required HealthSummaryModel healthSummary,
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
              t.healthSummary,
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
        Builder(
          builder: (_) {
            // Only show rows that actually have data — an empty "Allergies : "
            // with nothing after it looked broken. Sleep is shown only when a
            // real duration is on file (both bounds > 0).
            final hasSleep =
                (healthSummary.minSleep ?? 0) > 0 ||
                (healthSummary.maxSleep ?? 0) > 0;
            final rows = <Widget>[
              if ((healthSummary.issue ?? '').trim().isNotEmpty)
                _buildSummaryRow(
                    title: t.summaryIssue, subTitle: healthSummary.issue!),
              if ((healthSummary.allergies ?? '').trim().isNotEmpty)
                _buildSummaryRow(
                    title: t.summaryAllergies, subTitle: healthSummary.allergies!),
              if ((healthSummary.medications ?? '').trim().isNotEmpty)
                _buildSummaryRow(
                    title: t.summaryMedications, subTitle: healthSummary.medications!),
              if ((healthSummary.lifeStyle ?? '').trim().isNotEmpty)
                _buildSummaryRow(
                    title: t.summaryLifeStyle, subTitle: healthSummary.lifeStyle!),
              if (hasSleep)
                _buildSummaryRow(
                  title: t.summarySleepDuration,
                  subTitle: t.sleepHours(
                      '${healthSummary.minSleep}', '${healthSummary.maxSleep}'),
                ),
            ];
            return _buildCommonCard(
              child: rows.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          t.noHealthSummary,
                          style: const TextStyle(
                            fontFamily: "PoppinsRegular",
                            color: Color(0xFF939393),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                  : Column(spacing: 4, children: rows),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummaryRow({required String title, required String subTitle}) {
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

  Widget _buildPreviousReportsSection({
    required AppLocalizations t,
    required List<ProfileReportModel> previousReports,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/life_line_report_icon.svg',
              height: 20,
              width: 18,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.previousReports,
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
        if (previousReports.isEmpty)
          _buildCommonCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  t.noReportsUploaded,
                  style: const TextStyle(
                    fontFamily: "PoppinsRegular",
                    color: Color(0xFF939393),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          )
        else
          ListView.separated(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: previousReports.length,
            itemBuilder: (_, index) {
              final report = previousReports[index];
              return _buildReportCard(
                t: t,
                date: report.date ?? DateTime(2025),
                fileName: report.file ?? "",
                fileUrl: report.fileUrl,
                isAssessment: report.isAssessment,
              );
            },
            separatorBuilder: (_, _) {
              return const SizedBox(height: 8);
            },
          ),
      ],
    );
  }

  Widget _buildReportCard({
    required AppLocalizations t,
    required DateTime date,
    required String fileName,
    String? fileUrl,
    bool isAssessment = false,
  }) {
    final hasUrl = fileUrl != null && fileUrl.isNotEmpty;
    return _buildCommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${t.reportFieldDate} : ',
                style: const TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(0xFF797373),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                ),
              ),
              Text(
                DateFormat('dd MMMM yyyy').format(date),
                style: const TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Report name row.
          if (fileName.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t.labelReport} : ',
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
                    fileName,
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
            ),
          const SizedBox(height: 4),
          // Action row: open the file, or (for assessment entries) the
          // assessment view.
          if (hasUrl)
            GestureDetector(
              onTap: () => _openReport(fileUrl),
              child: Row(
                children: [
                  Text(t.actionViewDocument,
                      style: const TextStyle(
                        fontFamily: "PoppinsRegular",
                        color: Color(activeColor),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      )),
                  const SizedBox(width: 6),
                  const Icon(Icons.open_in_new, size: 15, color: Color(activeColor)),
                ],
              ),
            )
          else if (isAssessment)
            Builder(
              builder: (context) => GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssessmentScreen()),
                ),
                child: Row(
                  children: [
                    Text(t.viewAssessment,
                        style: const TextStyle(
                          fontFamily: "PoppinsRegular",
                          color: Color(activeColor),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                        )),
                    const SizedBox(width: 6),
                    const Icon(Icons.assignment_outlined,
                        size: 15, color: Color(activeColor)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Open a report's document in the browser / external viewer.
  Future<void> _openReport(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
}
