import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/screens/user_profile_main_screen_components/user_profile_details_screen.dart';
import 'package:therayu_user/screens/user_profile_main_screen_components/user_profile_doctor_diagnosis_screen.dart';
import 'package:therayu_user/screens/user_profile_main_screen_components/user_profile_medical_reports_screen.dart';
import 'package:therayu_user/screens/user_profile_main_screen_components/user_profile_progress_update_screen.dart';
import 'package:therayu_user/screens/user_profile_main_screen_components/user_profile_treatment_plan_screen.dart';
import 'package:therayu_user/utils/colors.dart';

class UserProfileMainScreen extends StatelessWidget {
  /// Tab to open on first display: 0=Personal, 1=Diagnosis, 2=Treatment,
  /// 3=Medical Reports, 4=Progress.
  final int initialTabIndex;
  const UserProfileMainScreen({super.key, this.initialTabIndex = 0});

  /// BMI from height (cm) + weight (kg); null if either is missing.
  static double? _computeBmi(double? heightCm, double? weightKg) {
    if (heightCm == null || weightKg == null || heightCm <= 0) return null;
    final m = heightCm / 100.0;
    return weightKg / (m * m);
  }

  /// Read-only BMI category label (CDC ranges) shown on the profile.
  static String _bmiCategory(AppLocalizations t, double? bmi) {
    if (bmi == null) return '';
    if (bmi < 18.5) return t.bmiUnderweight;
    if (bmi < 25) return t.bmiHealthy;
    if (bmi < 30) return t.bmiOverweight;
    return t.bmiObese;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
        appBar: AppBar(
          title: Text(
            t.profileTitle,
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(primaryColor),
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: -0.32,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 24),
          actions: [
            GestureDetector(
              // Root navigator — the profile lives in a bottom-nav tab whose
              // navigator doesn't know this route, so a plain pushNamed failed.
              onTap: () => Navigator.of(context, rootNavigator: true)
                  .pushNamed('user_settings_hub'),
              child: const Icon(Icons.settings_outlined, size: 22),
            ),
          ],
        ),
        body: BlocBuilder<UserProfileBloc, UserProfileState>(
          builder: (context, state) {
            final bool isLoading =
                state is UserProfileLoading || state is UserProfileInitial;
            final userProfile = state is UserProfileLoaded
                ? state.userProfileModel
                : state is ProgressLogSubmitting
                ? state.userProfileModel
                : state is ProgressLogSubmitted
                ? state.userProfileModel
                : null;
            if (state is UserProfileError) {
              return Center(
                child: Text(
                  t.profileLoadFailed,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              );
            }
            return DefaultTabController(
              length: 5,
              initialIndex: initialTabIndex,
              child: Column(
                children: [
                  _buildProfileHeader(
                    t: t,
                    isLoading: isLoading,
                    name: userProfile?.name,
                    address: userProfile?.address,
                    height: userProfile?.height,
                    weight: userProfile?.weight,
                    age: userProfile?.age,
                    gender: userProfile?.gender,
                    profileUrl: userProfile?.profileUrl,
                    bmi: userProfile?.bmi ??
                        _computeBmi(userProfile?.height, userProfile?.weight),
                  ),
                  _buildTabBar(t),
                  Expanded(
                    child: TabBarView(
                      children: [
                        UserProfileDetailsScreen(
                          personalProfile: userProfile?.personalProfile,
                          isLoading: isLoading,
                        ),
                        UserProfileDoctorDiagnosisScreen(
                          doctorDiagnosis: userProfile?.doctorDiagnosisModel,
                          treatmentPlan: userProfile?.treatmentPlanModel,
                          patientName: userProfile?.name,
                          isLoading: isLoading,
                        ),
                        UserProfileTreatmentPlanScreen(
                          treatmentPlanModel: userProfile?.treatmentPlanModel,
                          isLoading: isLoading,
                        ),
                        UserProfileMedicalReportsScreen(
                          diagnosticReports: userProfile?.diagnosticReports,
                          clinicalTests: userProfile?.clinicalTest,
                          patientName: userProfile?.name,
                          isLoading: isLoading,
                        ),
                        UserProfileProgressUpdateScreen(
                          progressModel: userProfile?.progressModel,
                          isLoading: isLoading,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
    );
  }

  Widget _buildProfileHeader({
    required AppLocalizations t,
    bool isLoading = true,
    required String? name,
    required String? address,
    required double? height,
    required double? weight,
    required int? age,
    required double? bmi,
    String? gender,
    String? profileUrl,
  }) {
    return SizedBox(
      height: 192,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            left: 0,
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF239CAE), Color(0xFF46C2CC)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 24,
            right: 24,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Builder(builder: (_) {
                  final hasPhoto = profileUrl != null && profileUrl.isNotEmpty;
                  IconData icon;
                  switch (gender?.toUpperCase()) {
                    case 'F':
                    case 'FEMALE':
                      icon = Icons.woman;
                      break;
                    case 'M':
                    case 'MALE':
                      icon = Icons.man;
                      break;
                    default:
                      icon = Icons.person;
                  }
                  return CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        hasPhoto ? NetworkImage(profileUrl) : null,
                    child: hasPhoto
                        ? null
                        : Icon(icon, size: 46, color: const Color(primaryColor)),
                  );
                }),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        isLoading
                            ? Container(
                                height: 16,
                                width: 160,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFFFF),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              )
                            : Text(
                                name ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFFFFFFF),
                                  fontFamily: "PoppinsRegular",
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  letterSpacing: -0.32,
                                ),
                              ),
                        const SizedBox(height: 6),
                        isLoading
                            ? Container(
                                height: 14,
                                width: 160,
                                decoration: BoxDecoration(
                                  color: const Color(inactiveColor).withAlpha(40),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              )
                            : Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      address == null ? "" : address.split(', ').first,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(inactiveColor),
                                        fontWeight: FontWeight.w400,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  // Only show the second part when the address
                                  // actually has more than one part — otherwise
                                  // a single-word address (e.g. "Mumbai") was
                                  // rendered twice (first == last).
                                  if (address != null &&
                                      address.split(', ').length > 1) ...[
                                    const SizedBox(width: 6),
                                    const CircleAvatar(
                                      radius: 2,
                                      backgroundColor: Color(primaryColor),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        address.split(', ').last,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(inactiveColor),
                                          fontWeight: FontWeight.w400,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            right: 0,
            left: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildUserDetailColumn(
                    isLoading: isLoading,
                    value: height != null ? "${height.toStringAsFixed(0)} cm" : "—",
                    label: t.labelHeight,
                  ),
                  _buildUserDetailColumn(
                    isLoading: isLoading,
                    value: weight != null ? "${weight.toStringAsFixed(0)} kg" : "—",
                    label: t.labelWeight,
                  ),
                  _buildUserDetailColumn(
                    isLoading: isLoading,
                    value: age != null ? t.ageYrs('$age') : "—",
                    label: t.labelAge,
                  ),
                  _buildUserDetailColumn(
                    isLoading: isLoading,
                    value: bmi != null ? bmi.toStringAsFixed(1) : "—",
                    label: bmi != null ? t.bmiWithCategory(_bmiCategory(t, bmi)) : t.labelBmi,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDetailColumn({
    required bool isLoading,
    required String value,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isLoading)
          Container(
            height: 16,
            width: 60,
            decoration: BoxDecoration(
              color: const Color(inactiveColor).withAlpha(40),
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else
          Text(
            value,
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(primaryColor),
              fontWeight: FontWeight.w500,
              fontSize: 16,
              letterSpacing: -0.32,
            ),
          ),
        const SizedBox(height: 4),
        if (isLoading)
          Container(
            height: 12,
            width: 30,
            decoration: BoxDecoration(
              color: const Color(inactiveColor).withAlpha(40),
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else
          Text(
            label,
            style: const TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(0xFF979797),
              fontWeight: FontWeight.w600,
              fontSize: 12,
              letterSpacing: -0.32,
            ),
          ),
      ],
    );
  }

  Widget _buildTabBar(AppLocalizations t) {
    return SizedBox(
      height: kTextTabBarHeight,
      child: TabBar(
        isScrollable: true,
        labelPadding: const EdgeInsets.symmetric(horizontal: 16),
        indicatorColor: const Color(secondaryColor),
        tabAlignment: TabAlignment.start,
        indicatorWeight: 2,
        tabs: [
          Tab(text: t.tabPersonalProfile),
          Tab(text: t.tabDoctorDiagnosis),
          Tab(text: t.tabTreatmentPlan),
          Tab(text: t.reportsTitle),
          Tab(text: t.tabProgressUpdate),
        ],
      ),
    );
  }
}
