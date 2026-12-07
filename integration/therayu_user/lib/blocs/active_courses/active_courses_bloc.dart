import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/services/courses_service.dart';
import 'active_courses_event.dart';
import 'active_courses_state.dart';

class ActiveCoursesBloc extends Bloc<ActiveCoursesEvent, ActiveCoursesState> {

  final CoursesService courseService;

  ActiveCoursesBloc(this.courseService) : super(const ActiveCoursesState()) {
    on<LoadActiveCoursesScreen>(_onLoadCourses);
    on<RefreshActiveCoursesScreen>(_onRefreshCourses);
  }

  Future<void> _onLoadCourses(
    LoadActiveCoursesScreen event,
    Emitter<ActiveCoursesState> emit,
  ) async {
    emit(
      state.copyWith(isActiveCourseLoading: true, isPastCoursesLoading: true),
    );

    // Fire all APIs in parallel
    await Future.wait([_loadActiveCourse(emit), _loadPastCourses(emit)]);
  }

  Future<void> _onRefreshCourses(
    RefreshActiveCoursesScreen event,
    Emitter<ActiveCoursesState> emit,
  ) async {
    add(const LoadActiveCoursesScreen());
  }

  Future<void> _loadActiveCourse(Emitter<ActiveCoursesState> emit) async {
    try {
      final data = await courseService.fetchActiveCourses();
      emit(state.copyWith(activeCourses: data, isActiveCourseLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isActiveCourseLoading: false,
          activeCoursesError: e.toString(),
        ),
      );
    }
  }

  Future<void> _loadPastCourses(Emitter<ActiveCoursesState> emit) async {
    try {
      final data = await courseService.fetchPastCourses();
      emit(state.copyWith(pastCourses: data, isPastCoursesLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isPastCoursesLoading: false,
          pastCoursesError: e.toString(),
        ),
      );
    }
  }
}
