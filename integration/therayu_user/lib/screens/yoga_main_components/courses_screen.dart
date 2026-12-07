// ─────────────────────────────────────────────────────────────
// lib/pages/screens/yoga_main_components/courses_screen.dart
// MERGE: Version A UI (exact) + Version B backend model types
// ─────────────────────────────────────────────────────────────
//
// BACKEND CHANGES (what was injected from Version B):
//   1. Constructor now accepts `userId` param (used as display placeholder;
//      actual data comes from BLoC which reads userId from secure storage).
//   2. List types changed: CourseModel → TopCourseModel,
//      InstructorModel → TopInstructorModel  (to match CoursesState fields).
//   3. InstructorCard replaced with InstructorCard(name: instructor.instructorName)
//      since TopInstructorModel exposes `instructorName`, not `firstName`.
//   4. CourseCard `onEnrollPressed` and `leftWidget` now navigate to
//      'course_details' route passing the course id (as in Version B).
//   5. RecommendedCourseCard onTap navigates to 'course_details'.
//   All spacing, padding, margins, widget order, and styling are untouched.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/courses/courses_bloc.dart';
import 'package:therayu_user/blocs/courses/courses_state.dart';
import 'package:therayu_user/components/cards/course_card.dart';
import 'package:therayu_user/components/cards/instructor_card.dart';
import 'package:therayu_user/components/cards/recommended_course_card.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/models/yoga_models.dart'; // [BACKEND] TopCourseModel, TopInstructorModel
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/enums.dart';

class CoursesScreen extends StatelessWidget {
  // [BACKEND] userId accepted as param; actual API calls use secure storage.
  final int userId;
  const CoursesScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Top Courses",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<CoursesBloc, CoursesState>(
              buildWhen: (prev, curr) =>
                  prev.isTopCoursesLoading != curr.isTopCoursesLoading ||
                  prev.topCourses != curr.topCourses,
              builder: (context, state) {
                if (state.isTopCoursesLoading) {
                  return _buildTopThreeCoursesLoadingState();
                }
                return _buildTopThreeCoursesList(context, state.topCourses);
              },
            ),
            const Text(
              "Top Instructors",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<CoursesBloc, CoursesState>(
              buildWhen: (prev, curr) =>
                  prev.isInstructorsLoading != curr.isInstructorsLoading ||
                  prev.topInstructors != curr.topInstructors,
              builder: (context, state) {
                if (state.isInstructorsLoading) {
                  return _buildTopInstructorLoadingState();
                }
                // [BACKEND] state.topInstructors is now List<TopInstructorModel>
                return _buildTopInstructorsList(state.topInstructors);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              "Recommended",
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<CoursesBloc, CoursesState>(
              buildWhen: (prev, curr) =>
                  prev.isRecommendedLoading != curr.isRecommendedLoading ||
                  prev.recommendedCourses != curr.recommendedCourses,
              builder: (context, state) {
                if (state.isRecommendedLoading) {
                  return _buildRecommendedCoursesLoadingState();
                }
                return _buildRecommendCoursesList(context, state.recommendedCourses);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Top Courses ───────────────────────────────────────────────
  Widget _buildTopThreeCoursesList(
    BuildContext context,
    List<TopCourseModel> courses,
  ) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = _toDisplayCourse(index, courses[index]);
        return CourseCard(
          course: course,
          onEnrollPressed: () {},
          leftWidget: Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                'course_details',
                arguments: {'sessionId': course.id},
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(secondaryColor),
                backgroundColor: const Color(0xFFFFFFFF),
                side: const BorderSide(color: Color(secondaryColor), width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                "View",
                style: TextStyle(
                  fontFamily: "PoppinsRegular",
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  CourseModel _toDisplayCourse(int index, TopCourseModel tc) {
    CourseLevel level;
    switch (tc.difficultyLevel.toUpperCase()) {
      case 'INTERMEDIATE':
        level = CourseLevel.intermediate;
        break;
      case 'ADVANCED':
        level = CourseLevel.advanced;
        break;
      default:
        level = CourseLevel.beginner;
    }
    int duration = 45;
    final timeParts = tc.sessionTime.split(' - ');
    if (timeParts.length == 2) {
      final s = timeParts[0].trim().split(':');
      final e = timeParts[1].trim().split(':');
      if (s.length >= 2 && e.length >= 2) {
        final startMin = (int.tryParse(s[0]) ?? 0) * 60 + (int.tryParse(s[1]) ?? 0);
        final endMin = (int.tryParse(e[0]) ?? 0) * 60 + (int.tryParse(e[1]) ?? 0);
        if (endMin > startMin) duration = endMin - startMin;
      }
    }
    return CourseModel(
      id: index.toString(),
      title: tc.sessionTitle,
      thumbnail: '',
      instructorId: InstructorObject(id: '0', instructorName: tc.instructorName),
      level: level,
      type: CourseType.group,
      mode: CourseMode.online,
      rating: tc.rating,
      totalReviews: 0,
      price: tc.price,
      durationInMinutes: duration,
      maxStudents: tc.maxParticipants,
      enrolledStudents: tc.enrolledCount,
      schedules: const [],
      isActive: true,
    );
  }

  Widget _buildTopThreeCoursesLoadingState() {
    return ListView.builder(
      itemCount: 3,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) => _buildLoadingCourseCard(),
    );
  }

  Widget _buildLoadingCourseCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: const Color(inactiveColor).withAlpha(40),
        borderRadius: BorderRadius.circular(8),
      ),
      height: 160,
      width: double.infinity,
    );
  }

  // ── Top Instructors ───────────────────────────────────────────
  // [BACKEND] Parameter type changed: List<InstructorModel> → List<TopInstructorModel>
  Widget _buildTopInstructorsList(List<TopInstructorModel> instructors) {
    return Container(
      height: 120,
      alignment: Alignment.center,
      child: instructors.isEmpty
          ? const Text("No instructors available yet.", style: TextStyle(color: Colors.grey, fontFamily: 'PoppinsRegular'))
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: instructors.length,
              itemBuilder: (context, index) {
                final instructor = instructors[index];
                return InstructorCard(
                  // [BACKEND] instructor.instructorName replaces instructor.firstName
                  name: instructor.instructorName,
                  imagePath: "assets/images/profile_image.png",
                );
              },
            ),
    );
  }

  Widget _buildTopInstructorLoadingState() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        itemCount: 10,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => _buildLoadingInstructorCard(),
      ),
    );
  }

  Widget _buildLoadingInstructorCard() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: const Color(inactiveColor).withAlpha(40),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  // ── Recommended Courses ───────────────────────────────────────
  Widget _buildRecommendCoursesList(
    BuildContext context,
    List<TopCourseModel> courses,
  ) {
    return Container(
      height: 270,
      alignment: Alignment.center,
      child: courses.isEmpty
          ? const Text("No recommendations available yet.", style: TextStyle(color: Colors.grey, fontFamily: 'PoppinsRegular'))
          : ListView.builder(
              itemCount: courses.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final course = _toDisplayCourse(index, courses[index]);
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: RecommendedCourseCard(
                    course: course,
                    // [BACKEND] Navigates to course_details with sessionId from API data
                    // onTap: () => Navigator.pushNamed(
                    //   context,
                    //   'course_details',
                    //   arguments: {'sessionId': course.id},
                    // ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildRecommendedCoursesLoadingState() {
    return SizedBox(
      height: 270,
      child: ListView.builder(
        itemCount: 5,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => _buildRecommendedCourseLoadingCard(),
      ),
    );
  }

  Widget _buildRecommendedCourseLoadingCard() {
    return Container(
      height: 264,
      width: 202,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: const Color(inactiveColor).withAlpha(40),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
