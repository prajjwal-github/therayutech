// lib/blocs/courses/courses_state.dart

import 'package:therayu_user/models/yoga_models.dart';

class CoursesState {
  final bool isTopCoursesLoading;
  final bool isInstructorsLoading;
  final bool isRecommendedLoading;

  final List<TopCourseModel> topCourses;
  final List<TopInstructorModel> topInstructors;
  final List<TopCourseModel> recommendedCourses;

  final String? topCoursesError;
  final String? instructorsError;
  final String? recommendedError;

  const CoursesState({
    this.isTopCoursesLoading = false,
    this.isInstructorsLoading = false,
    this.isRecommendedLoading = false,
    this.topCourses = const [],
    this.topInstructors = const [],
    this.recommendedCourses = const [],
    this.topCoursesError,
    this.instructorsError,
    this.recommendedError,
  });

  CoursesState copyWith({
    bool? isTopCoursesLoading,
    bool? isInstructorsLoading,
    bool? isRecommendedLoading,
    List<TopCourseModel>? topCourses,
    List<TopInstructorModel>? topInstructors,
    List<TopCourseModel>? recommendedCourses,
    String? topCoursesError,
    String? instructorsError,
    String? recommendedError,
  }) {
    return CoursesState(
      isTopCoursesLoading: isTopCoursesLoading ?? this.isTopCoursesLoading,
      isInstructorsLoading: isInstructorsLoading ?? this.isInstructorsLoading,
      isRecommendedLoading: isRecommendedLoading ?? this.isRecommendedLoading,
      topCourses: topCourses ?? this.topCourses,
      topInstructors: topInstructors ?? this.topInstructors,
      recommendedCourses: recommendedCourses ?? this.recommendedCourses,
      topCoursesError: topCoursesError ?? this.topCoursesError,
      instructorsError: instructorsError ?? this.instructorsError,
      recommendedError: recommendedError ?? this.recommendedError,
    );
  }
}