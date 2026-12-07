// ─────────────────────────────────────────────────────────────
// lib/pages/screens/yoga_main_screen.dart
// MERGE: Version A UI (exact) + Version B const/userId fixes
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:therayu_user/blocs/active_courses/active_courses_bloc.dart';
import 'package:therayu_user/blocs/active_courses/active_courses_event.dart';
import 'package:therayu_user/blocs/courses/courses_bloc.dart';
import 'package:therayu_user/blocs/courses/courses_event.dart';
import 'package:therayu_user/screens/yoga_main_components/active_courses_screen.dart';
import 'package:therayu_user/screens/yoga_main_components/courses_screen.dart';
import 'package:therayu_user/services/courses_service.dart';
import 'package:therayu_user/services/instructor_service.dart';
import 'package:therayu_user/utils/colors.dart';

class YogaMainScreen extends StatelessWidget {
  const YogaMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // [BACKEND] LoadCoursesScreen event fires immediately to fetch
          // topCourses, topInstructors, and recommendedCourses via CoursesBloc.
          create: (_) =>
              CoursesBloc(CoursesService(), InstructorService())
                ..add(const LoadCoursesScreen()),
        ),
        BlocProvider(
          // [BACKEND] LoadActiveCoursesScreen event fires immediately to fetch
          // ongoing and past sessions via ActiveCoursesBloc.
          create: (_) =>
              ActiveCoursesBloc(CoursesService())
                ..add(const LoadActiveCoursesScreen()),
        ),
      ],
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          // ── AppBar: exact Version A layout ──────────────────
          appBar: AppBar(
            title: const Text(
              "Yoga",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            actionsPadding: const EdgeInsets.symmetric(horizontal: 16),
            actions: [
              const Icon(Icons.search, size: 22),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(kTextTabBarHeight),
              child: TabBar(
                indicatorWeight: 2,
                tabs: [
                  Tab(text: "Courses"),
                  Tab(text: "Active Courses"),
                ],
              ),
            ),
          ),
          body: const TabBarView(
            children: [
              // [BACKEND] userId: 0 is a placeholder — actual userId is read
              // from FlutterSecureStorage inside CoursesService / ActiveCoursesBloc.
              CoursesScreen(userId: 0),
              ActiveCoursesScreen(userId: 0),
            ],
          ),
        ),
      ),
    );
  }
}
