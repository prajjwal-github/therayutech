// lib/blocs/active_courses/active_courses_state.dart

import 'package:therayu_user/models/yoga_models.dart';

class ActiveCoursesState {
  final bool isActiveCourseLoading;
  final bool isPastCoursesLoading;

  final List<UserOngoingSessionModel> activeCourses;
  final List<UserPastSessionModel> pastCourses;

  final String? activeCoursesError;
  final String? pastCoursesError;

  const ActiveCoursesState({
    this.isActiveCourseLoading = false,
    this.isPastCoursesLoading = false,
    this.activeCourses = const [],
    this.pastCourses = const [],
    this.activeCoursesError,
    this.pastCoursesError,
  });

  ActiveCoursesState copyWith({
    bool? isActiveCourseLoading,
    bool? isPastCoursesLoading,
    List<UserOngoingSessionModel>? activeCourses,
    List<UserPastSessionModel>? pastCourses,
    String? activeCoursesError,
    String? pastCoursesError,
  }) {
    return ActiveCoursesState(
      isActiveCourseLoading: isActiveCourseLoading ?? this.isActiveCourseLoading,
      isPastCoursesLoading: isPastCoursesLoading ?? this.isPastCoursesLoading,
      activeCourses: activeCourses ?? this.activeCourses,
      pastCourses: pastCourses ?? this.pastCourses,
      activeCoursesError: activeCoursesError ?? this.activeCoursesError,
      pastCoursesError: pastCoursesError ?? this.pastCoursesError,
    );
  }
}