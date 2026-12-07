import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/screens/feature_walkthrough.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_user/providers/notifications_provider.dart';

import 'package:therayu_user/blocs/home/home_bloc.dart';
import 'package:therayu_user/blocs/home/home_event.dart';
import 'package:therayu_user/blocs/schedule/schedule_bloc.dart';
import 'package:therayu_user/blocs/schedule/schedule_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';

import 'package:therayu_user/screens/doctor_details_main_screen.dart';
import 'package:therayu_user/screens/home_page.dart';
import 'package:therayu_user/screens/exercise_library/exercise_detail_screen.dart';
import 'package:therayu_user/screens/exercise_library/exercise_library_screen.dart';
import 'package:therayu_user/screens/user_settings/app_settings_screen.dart';
import 'package:therayu_user/screens/user_settings/edit_profile_screen.dart';
import 'package:therayu_user/screens/user_settings/user_settings_hub_screen.dart';
import 'package:therayu_user/screens/lab/lab_booking_screen.dart';
import 'package:therayu_user/screens/lab/lab_category_screen.dart';
import 'package:therayu_user/screens/lab/lab_list_screen.dart';
import 'package:therayu_user/screens/lab/lab_payment_screen.dart';
import 'package:therayu_user/screens/lab/lab_tests_screen.dart';
import 'package:therayu_user/screens/notifications_screen.dart';
import 'package:therayu_user/screens/physio_ayurveda_screen.dart';
import 'package:therayu_user/screens/pill_list_screen.dart';
import 'package:therayu_user/screens/schedule_screen.dart';
import 'package:therayu_user/screens/enrollment_success_screen.dart';
import 'package:therayu_user/screens/payment_screen.dart';
import 'package:therayu_user/screens/yoga_main_components/course_details_screen.dart';
import 'package:therayu_user/screens/yoga_main_components/wishlist_screen.dart';
import 'package:therayu_user/screens/yoga_main_components/yoga_enroll_calendar_screen.dart';
import 'package:therayu_user/screens/yoga_main_screen.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/screens/assessment_screen.dart';

import 'instructor_profile_screen.dart';
import 'user_profile_main_screen.dart';

class BottomNavBar extends ConsumerStatefulWidget {
  const BottomNavBar({super.key});

  @override
  ConsumerState<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends ConsumerState<BottomNavBar> {
  int _selectedIndex = 0;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = List.generate(5, (index) {
      return _buildTabNavigator(
        index: index,
        onGenerateRoute: _getRouteFactory(index),
      );
    });
    // Reload per-user data whenever the home shell is (re)built — e.g. right
    // after a fresh login. The data blocs live above the auth navigation and
    // otherwise load only once, so without this a login (or account switch)
    // shows the previous session's data until a manual pull-to-refresh.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeBloc>().add(LoadHomeData());
      context.read<ScheduleBloc>().add(LoadSchedule());
      context.read<UserProfileBloc>().add(LoadUserProfileData());
    });
    // First-open feature walkthrough (shown once).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FeatureWalkthrough.showOnce(context);
    });
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      _showComingSoon();
      return;
    }
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      context.read<HomeBloc>().add(LoadHomeData());
    } else if (index == 2) {
      context.read<ScheduleBloc>().add(LoadSchedule());
    } else if (index == 4) {
      context.read<UserProfileBloc>().add(LoadUserProfileData());
    }
  }

  void _showComingSoon() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.self_improvement, color: Color(0xFF66BB6A), size: 30),
            ),
            const SizedBox(height: 16),
            const Text(
              'Coming Soon',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A3547),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Yoga sessions are on their way.\nStay tuned for updates!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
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
          switch (settings.name) {
            case 'exercise_library':
              return MaterialPageRoute(
                builder: (_) => const ExerciseLibraryScreen(),
                settings: settings,
              );
            case 'exercise_detail':
              return MaterialPageRoute(
                builder: (_) => const ExerciseDetailScreen(),
                settings: settings,
              );
            case 'lab_category':
              return MaterialPageRoute(
                builder: (_) => const LabCategoryScreen(),
                settings: settings,
              );
            case 'lab_list':
              return MaterialPageRoute(
                builder: (_) => const LabListScreen(),
                settings: settings,
              );
            case 'lab_tests':
              return MaterialPageRoute(
                builder: (_) => const LabTestsScreen(),
                settings: settings,
              );
            case 'lab_booking':
              return MaterialPageRoute(
                builder: (_) => const LabBookingScreen(),
                settings: settings,
              );
            case 'lab_payment':
              return MaterialPageRoute(
                builder: (_) => const LabPaymentScreen(),
                settings: settings,
              );
            case 'yoga_main':
              return MaterialPageRoute(
                builder: (_) => const YogaMainScreen(),
                settings: settings,
              );
            case 'pill_remainder':
              return MaterialPageRoute(
                builder: (_) => const PillReminderScreen(),
                settings: settings,
              );
            case 'notifications':
              return MaterialPageRoute(
                builder: (_) => const NotificationsScreen(),
                settings: settings,
              );
            case 'physio_ayurveda':
              return MaterialPageRoute(
                builder: (_) => const PhysioAyurvedaScreen(),
                settings: settings,
              );
            case 'doctor_details':
              final doctorId = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => DoctorDetailsMainScreen(doctorId: doctorId),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => HomePage(),
                settings: settings,
              );
          }
        };
      case 1:
        return (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (_) => const YogaMainScreen(),
                settings: settings,
              );
            case 'instructor_profile':
              return MaterialPageRoute(
                builder: (_) => const InstructorProfileScreen(),
                settings: settings,
              );
            case 'course_details':
              return MaterialPageRoute(
                builder: (_) => const CourseDetailsScreen(),
                settings: settings,
              );
            case 'yoga_enroll_calendar':
              return MaterialPageRoute(
                builder: (_) => const YogaEnrollCalendarScreen(),
                settings: settings,
              );
            case 'payment':
              return MaterialPageRoute(
                builder: (_) => const PaymentScreen(),
                settings: settings,
              );
            case 'enrollment_success':
              return MaterialPageRoute(
                builder: (_) => const EnrollmentSuccessScreen(),
                settings: settings,
              );
            case 'wishlist':
              return MaterialPageRoute(
                builder: (_) => const WishlistScreen(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const YogaMainScreen(),
                settings: settings,
              );
          }
        };
      case 2:
        return (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (_) => const ScheduleScreen(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const ScheduleScreen(),
                settings: settings,
              );
          }
        };
      case 3:
        return (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (_) => const PhysioAyurvedaScreen(),
                settings: settings,
              );
            case 'doctor_details':
              final doctorId = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => DoctorDetailsMainScreen(doctorId: doctorId),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const PhysioAyurvedaScreen(),
                settings: settings,
              );
          }
        };
      case 4:
        return (settings) {
          switch (settings.name) {
            case 'user_settings_hub':
              return MaterialPageRoute(
                builder: (_) => const UserSettingsHubScreen(),
                settings: settings,
              );
            case 'edit_profile':
              return MaterialPageRoute(
                builder: (_) => const EditProfileScreen(),
                settings: settings,
              );
            case 'app_settings':
              return MaterialPageRoute(
                builder: (_) => const AppSettingsScreen(),
                settings: settings,
              );
            case 'assessments':
              return MaterialPageRoute(
                builder: (_) => const AssessmentScreen(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const UserProfileMainScreen(),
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
    ref.listen<int>(selectedTabProvider, (_, tab) {
      if (tab != _selectedIndex) _onItemTapped(tab);
    });
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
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
        body: IndexedStack(
          index: _selectedIndex,
          children: _tabs,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0xFF979796).withAlpha(41),
                blurRadius: 30,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedItemColor: const Color(activeColor),
            unselectedItemColor: const Color(inactiveColor),
            selectedFontSize: 11,
            unselectedFontSize: 11,
            selectedLabelStyle: const TextStyle(
                fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600),
            unselectedLabelStyle:
                const TextStyle(fontFamily: 'PoppinsRegular'),
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: _buildIcon(Icons.home_outlined, 0),
                label: AppLocalizations.of(context).navHome,
              ),
              BottomNavigationBarItem(
                icon: _buildIcon(Icons.self_improvement_outlined, 1),
                label: AppLocalizations.of(context).navYoga,
              ),
              BottomNavigationBarItem(
                icon: _buildIcon(Icons.calendar_today_outlined, 2),
                label: AppLocalizations.of(context).navSchedule,
              ),
              BottomNavigationBarItem(
                icon: _buildAssetIcon('assets/icons/consult_doctor.png', 3),
                label: AppLocalizations.of(context).navConsult,
              ),
              BottomNavigationBarItem(
                icon: _buildIcon(Icons.person_outline, 4),
                label: AppLocalizations.of(context).navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(IconData iconData, int index) {
    return Icon(
      iconData,
      size: 24,
      color: _selectedIndex == index
          ? const Color(activeColor)
          : const Color(inactiveColor),
    );
  }

  /// Tab icon from a custom asset (monochrome PNG/SVG-rasterised), tinted to
  /// the selected/unselected color like the Material icons.
  Widget _buildAssetIcon(String asset, int index) {
    return ImageIcon(
      AssetImage(asset),
      size: 24,
      color: _selectedIndex == index
          ? const Color(activeColor)
          : const Color(inactiveColor),
    );
  }
}
