import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/services/courses_service.dart';
import 'package:therayu_user/services/instructor_service.dart';
import 'courses_event.dart';
import 'courses_state.dart';

class CoursesBloc extends Bloc<CoursesEvent, CoursesState> {

  final CoursesService courseService;
  final InstructorService instructorService;

  CoursesBloc(this.courseService, this.instructorService)
    : super(const CoursesState()) {
    on<LoadCoursesScreen>(_onLoadCourses);
    on<RefreshCoursesScreen>(_onRefreshCourses);
  }

  Future<void> _onLoadCourses(
    LoadCoursesScreen event,
    Emitter<CoursesState> emit,
  ) async {
    emit(
      state.copyWith(
        isTopCoursesLoading: true,
        isInstructorsLoading: true,
        isRecommendedLoading: true,
      ),
    );

    // Fire all APIs in parallel
    await Future.wait([
      _loadTopCourses(emit),
      _loadTopInstructors(emit),
      _loadRecommendedCourses(emit),
    ]);
  }

  Future<void> _onRefreshCourses(
    RefreshCoursesScreen event,
    Emitter<CoursesState> emit,
  ) async {
    add(const LoadCoursesScreen());
  }

  Future<void> _loadTopCourses(Emitter<CoursesState> emit) async {
    try {
      final data = await courseService.fetchTopCourses();
      emit(state.copyWith(topCourses: data, isTopCoursesLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isTopCoursesLoading: false,
          topCoursesError: e.toString(),
        ),
      );
    }
  }

  Future<void> _loadTopInstructors(Emitter<CoursesState> emit) async {
    try {
      final data = await instructorService.fetchTopInstructors();
      emit(state.copyWith(topInstructors: data, isInstructorsLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isInstructorsLoading: false,
          instructorsError: e.toString(),
        ),
      );
    }
  }

  Future<void> _loadRecommendedCourses(Emitter<CoursesState> emit) async {
    try {
      final data = await courseService.fetchRecommendedCourses();
      emit(
        state.copyWith(recommendedCourses: data, isRecommendedLoading: false),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isRecommendedLoading: false,
          recommendedError: e.toString(),
        ),
      );
    }
  }
}
