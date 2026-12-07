import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_doctor/yoga_app/pages/add_course/list_courses.dart';
import 'package:therayu_doctor/yoga_app/pages/dashboard.dart';
import 'package:therayu_doctor/yoga_app/pages/instructor_profile/instructor_profile_page.dart';
import 'package:therayu_doctor/yoga_app/pages/live_course/course_dashboard.dart';

class YogaBottomNavBar extends StatefulWidget {
  const YogaBottomNavBar({super.key});

  @override
  State<YogaBottomNavBar> createState() => _YogaBottomNavBarState();
}

class _YogaBottomNavBarState extends State<YogaBottomNavBar> {
  int _selectedIndex = 0;
  final Set<int> _builtTabs = {};
  final Color activeColor = Color(0xfb3FA5B1);
  final Color inactiveColor = Color(0xfb939393);

  // navigator for each tab
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _builtTabs.add(index); // Mark this tab as built
    });
  }

  Future<bool> _onWillPop() async {
    final currentNav = _navigatorKeys[_selectedIndex].currentState;
    if (currentNav != null && currentNav.canPop()) {
      currentNav.pop();
      return false; // handled by inner navigator
    }
    return true; // let system handle (will pop the whole BottomNavBar route)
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
            case 'courses':
              return MaterialPageRoute(
                builder: (_) => const CourseLibrary(selectedExerciseIndices: {}),
                settings: settings,
              );
            case 'yoga_live_consultation':
              return MaterialPageRoute(
                builder: (_) => const CourseDashboard(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (_) => const Dashboard(),
                settings: settings,
              );
          }
        };
      // case 1:
      //   return (settings) => MaterialPageRoute(
      //     builder: (_) => const UpcomingAppointments(),
      //     settings: settings,
      //   );
      case 2:
        return (settings) {
          return MaterialPageRoute(
            builder: (_) => const CourseLibrary(selectedExerciseIndices: {}),
            settings: settings,
          );
        };
      case 3:
        return (settings) {
          return MaterialPageRoute(
            builder: (_) => const InstructorProfilePage(),
            settings: settings,
          );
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
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Stack(
          children: List.generate(4, (index) {
            if (_selectedIndex == index) {
              // Build the selected screen
              return _buildTabNavigator(
                index: index,
                onGenerateRoute: _getRouteFactory(index),
              );
            } else if (_builtTabs.contains(index)) {
              // Show already-built screens but keep them hidden
              return Offstage(
                offstage: true,
                child: _buildTabNavigator(
                  index: index,
                  onGenerateRoute: _getRouteFactory(index),
                ),
              );
            } else {
              // Not built yet — return empty container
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
