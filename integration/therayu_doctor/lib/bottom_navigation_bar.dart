import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_bloc.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/caseload_dashboard_screen.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/feature_walkthrough.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/dashboard_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/My_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/doctor_profile_components/dr_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_final_routine.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_library.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/create_custom_exercise.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/create_physio_exercise.dart';

import 'doctor_app/pages/screens/demo_ai_video.dart';
import 'doctor_app/pages/screens/patient_reports/patient_list.dart';
import 'doctor_app/pages/screens/patient_reports/patient_report.dart';
import 'doctor_app/pages/screens/patient_profile.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;
  final Set<int> _builtTabs = {};
  final Color activeColor = Color(0xfb3FA5B1);
  final Color inactiveColor = Color(0xfb939393);

  late final ExerciseLibraryBloc _exerciseBloc;

  // navigator for each tab
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();
    _exerciseBloc = ExerciseLibraryBloc();
    // First-open feature walkthrough (shown once).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) DoctorFeatureWalkthrough.showOnce(context);
    });
  }

  @override
  void dispose() {
    _exerciseBloc.close();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _builtTabs.add(index); // Mark this tab as built
    });
  }

  Widget _buildTabNavigator({
    required int index,
    required RouteFactory onGenerateRoute,
  }) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: onGenerateRoute,
    );
  }

  RouteFactory _getRouteFactory(int index) {
    switch (index) {
      case 0:
        return (settings) {
          switch(settings.name) {
            case 'dashboard-profile':
              return MaterialPageRoute(
                builder: (_) => DashbordProfileScreen(),
                settings: settings,
              );
            case 'demo_ai_video':
              return MaterialPageRoute(
                builder: (_) => DemoAiVideo(isCameraEnabled: true, isMicrophoneEnabled: false),
                settings: settings,
              );
            case 'patient_list':
              return MaterialPageRoute(
                builder: (_) => PatientListScreen(),
                settings: settings,
              );
            case 'patient_report':
              return MaterialPageRoute(
                builder: (_) => PatientsReportScreen(),
                settings: settings,
              );
            case 'upcoming_appointments':
              return MaterialPageRoute(
                builder: (_) => const UpcomingAppointments(),
                settings: settings,
              );
            case 'caseload':
              return MaterialPageRoute(
                builder: (_) => const CaseloadDashboardScreen(),
                settings: settings,
              );
            case 'patient_profile':
              return MaterialPageRoute(
                builder: (_) => PatientProfileScreen(
                  userId: settings.arguments as int? ?? 0,
                ),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => DashbordProfileScreen(),
                settings: settings,
              );
          }
        };
      case 1:
        return (settings) => MaterialPageRoute(
          builder: (_) => const UpcomingAppointments(),
          settings: settings,
        );
      case 2:
        return (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (_) => const ExerciseLibraryPage(),
                settings: settings,
              );
            case 'create_custom_exercise':
              return MaterialPageRoute(
                builder: (_) => const CreateCustomExercise(),
                settings: settings,
              );
            case 'create_physio_exercise':
              return MaterialPageRoute(
                builder: (_) => const CreatePhysioExercise(),
                settings: settings,
              );
            case 'final_routine':
              return MaterialPageRoute(
                builder: (_) => ExerciseFinalRoutine(
                  appointmentId: settings.arguments as int?,
                ),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const ExerciseLibraryPage(),
                settings: settings,
              );
          }
        };
      case 3:
        return (settings) {
          switch (settings.name) {
            case 'dr_profile':
              return MaterialPageRoute(
                builder: (_) => const DrProfile(),
                settings: settings,
              );
            case 'settings':
              return MaterialPageRoute(
                builder: (_) => const Settings(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const DrProfile(),
                settings: settings,
              );
          }
        };
      default:
        return (settings) => MaterialPageRoute(
          builder: (_) => const SizedBox(),
          settings: settings,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // 1) If the current tab has a nested route open, pop it.
        final currentNav = _navigatorKeys[_selectedIndex].currentState;
        if (currentNav != null && currentNav.canPop()) {
          currentNav.pop();
          return;
        }
        // 2) At a tab root but not on Home → go back to Home tab.
        if (_selectedIndex != 0) {
          _onItemTapped(0);
          return;
        }
        // 3) On the Home root → exit the app.
        SystemNavigator.pop();
      },
      child: Scaffold(
        body: Stack(
          children: List.generate(4, (index) {
            final navigator = _buildTabNavigator(
              index: index,
              onGenerateRoute: _getRouteFactory(index),
            );

            // Wrap exercise tab with its BLoC (use .value to keep bloc alive across tab switches)
            final tabWidget = index == 2
                ? BlocProvider.value(
                    value: _exerciseBloc,
                    child: navigator,
                  )
                : navigator;

            if (_selectedIndex == index) {
              return tabWidget;
            } else if (_builtTabs.contains(index)) {
              return Offstage(offstage: true, child: tabWidget);
            } else {
              return const SizedBox.shrink();
            }
          }),
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Color(0xfbFFFFFF),
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: _buildIcon('assets/icons/home_outlined.svg', 0),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: _buildIcon('assets/icons/calendar_date_outlined.svg', 1),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: _buildIcon('assets/icons/dumbbell_outlined.svg', 2),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: _buildIcon('assets/icons/user_profile_outlined.svg', 3),
              label: "",
            ),
          ],
        ),
      ),
    );
  }

  // function to give active icon color
  Widget _buildIcon(String iconPath, int index) {
    return SvgPicture.asset(
      iconPath,
      colorFilter: ColorFilter.mode(
        _selectedIndex == index ? activeColor : inactiveColor,
        BlendMode.srcIn,
      ),
    );
  }
}
