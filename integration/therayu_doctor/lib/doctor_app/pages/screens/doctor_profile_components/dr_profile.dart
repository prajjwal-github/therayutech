import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/earning/earning_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_event.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/collapsed_profile_card.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/dr_profile_helper.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/review.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/schedule_screen.dart';
import 'about_page.dart';
import 'expanded_profile_card.dart';
import 'finance_page.dart';

class DrProfile extends StatelessWidget {
  const DrProfile({super.key});

  @override
  Widget build(BuildContext context) {
    PhysioProfile profileData = PhysioProfile();

    // Optional initial tab (0=About, 1=Schedule, 2=Finance, 3=Review) passed as
    // a route argument — lets "Set availability" open straight on Schedule.
    final args = ModalRoute.of(context)?.settings.arguments;
    final initialTab = (args is int && args >= 0 && args < 4) ? args : 0;

    return DefaultTabController(
      length: 4,
      initialIndex: initialTab,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => PhysioProfileBloc()..add(LoadPhysioProfile()),
          ),
          BlocProvider(create: (_) => ReviewBloc()..add(LoadReviews())),
          BlocProvider(create: (_) => EarningsBloc()..add(LoadEarnings())),
          BlocProvider(create: (_) => ClinicBloc()),
        ],
        child: BlocConsumer<PhysioProfileBloc, PhysioProfileState>(
          listener: (context, state) {
            if (state is PhysioProfileSaveSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile updated successfully.')),
              );
            } else if (state is PhysioProfileSaveError) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Couldn't save changes. Please try again."),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is PhysioProfileLoaded) {
              profileData = state.profileData;
            }
            return Scaffold(
              body: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverAppBar(
                      automaticallyImplyLeading: true,
                      expandedHeight: 350,
                      collapsedHeight: 100,
                      pinned: true,
                      floating: false,
                      snap: false,
                      elevation: 0,
                      backgroundColor: Colors.white, // prevents green flash
                      // CR2: share this doctor's public profile link. Opens the
                      // doctor's profile in the patient (User) app when
                      // installed, otherwise the web fallback page.
                      actions: [
                        if (profileData.drId != null)
                          IconButton(
                            icon: const Icon(Icons.share,
                                color: Color(0xFF0A3547)),
                            tooltip: 'Share profile',
                            onPressed: () {
                              final name = profileData.fullName ?? 'Doctor';
                              final link =
                                  'https://therayu.com/dr/${profileData.drId}';
                              const store =
                                  'https://play.google.com/store/apps/details?id=com.therayu.user';
                              SharePlus.instance.share(ShareParams(
                                subject: 'Dr. $name on Therayu',
                                text:
                                    'Consult Dr. $name on Therayu.\n\nView profile & book: $link\nGet the app: $store',
                              ));
                            },
                          ),
                      ],
                      flexibleSpace: LayoutBuilder(
                        builder: (context, constraints) {
                          final appBarHeight = constraints.biggest.height;
                          final collapsedHeight =
                              kToolbarHeight + kTextTabBarHeight; // 56 + 48
                          bool isCollapsed =
                              appBarHeight <= (collapsedHeight + 100);

                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              // Expanded Layout
                              if (!isCollapsed)
                                ExpandedProfileCard(
                                  name: profileData.fullName ?? "",
                                  email: profileData.email ?? "",
                                  specialisation:
                                      profileData.specialisation ?? "",
                                  city: (profileData.clinics?.isNotEmpty ?? false)
                                      ? profileData.clinics!.first.location
                                      : "",
                                  profilePicUrl: profileData.profilePic ?? "",
                                  drId: profileData.drId,
                                ),

                              // Collapsed Layout
                              if (isCollapsed) CollapsedProfileCard(
                                name: profileData.fullName ?? 'Doctor',
                                profilePicUrl: profileData.profilePic ?? '',
                              ),
                            ],
                          );
                        },
                      ),
                      bottom: PreferredSize(
                        preferredSize: Size.fromHeight(kTextTabBarHeight),
                        child: Container(
                          color: Colors.white,
                          child: const TabBar(
                            labelPadding: EdgeInsets.zero,
                            indicator: UnderlineTabIndicator(
                              borderSide: BorderSide(
                                width: 1.40,
                                color: Color(0XFF3FA5B1),
                              ),
                              insets: EdgeInsets.symmetric(horizontal: -10),
                            ),
                            labelColor: Color(0XFF0A3547),
                            unselectedLabelColor: Color(0XFF8B919E),
                            tabs: [
                              Tab(
                                child: Text(
                                  'About',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                    letterSpacing: -0.32,
                                  ),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  'Schedule',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                    letterSpacing: -0.32,
                                  ),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  'Finance',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                    letterSpacing: -0.32,
                                  ),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  'Review',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                    letterSpacing: -0.32,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ];
                },
                body: TabBarView(
                  children: [
                    AboutPage(
                      fullName: profileData.fullName,
                      experience: profileData.experience,
                      specialization: profileData.specialisation,
                      clinics: profileData.clinics,
                      qualification: profileData.qualification,
                      college: profileData.college,
                      registrationNumber: profileData.registrationNumber,
                      registrationCouncil: profileData.registrationCouncil,
                      registrationYear: profileData.registrationYear,
                      accountHolder: profileData.accountHolder,
                      accountNumber: profileData.accountNumber,
                      incompleteItems: profileData.incompleteItems,
                    ),
                    ScheduleScreen(
                      preloadedClinics: convertClinicsToClinicAddresses(
                        profileData.clinics,
                      ),
                      preloadedTimeSlots: profileData.availableTimeSlot,
                      preloadedOnlineFees:
                          profileData.onlineFees ?? profileData.doctorFees,
                      preloadedOfflineFees:
                          profileData.offlineFees ?? profileData.doctorFees,
                    ),
                    FinancePage(),
                    Review(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
