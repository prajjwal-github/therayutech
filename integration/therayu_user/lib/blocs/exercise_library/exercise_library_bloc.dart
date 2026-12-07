import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/exercise_library/exercise_library_event.dart';
import 'package:therayu_user/blocs/exercise_library/exercise_library_state.dart';
import 'package:therayu_user/services/exercise_library_service.dart';

class ExerciseLibraryBloc
    extends Bloc<ExerciseLibraryEvent, ExerciseLibraryState> {

  final ExerciseLibraryService _service = ExerciseLibraryService();

  ExerciseLibraryBloc() : super(ExerciseLibraryInitial()) {
    on<LoadExercises>(_onLoad);
    on<SearchExercises>(_onSearch);
    on<LoadExerciseDetail>(_onLoadDetail);
  }

  Future<void> _onLoad(
    LoadExercises event,
    Emitter<ExerciseLibraryState> emit,
  ) async {
    emit(ExerciseListLoading());
    try {
      final exercises = await _service.getExercises();
      emit(ExerciseListLoaded(exercises));
    } catch (e) {
      emit(ExerciseListError(e.toString()));
    }
  }

  Future<void> _onSearch(
    SearchExercises event,
    Emitter<ExerciseLibraryState> emit,
  ) async {
    emit(ExerciseListLoading());
    try {
      final exercises = event.query.isEmpty
          ? await _service.getExercises()
          : await _service.searchExercises(query: event.query);
      emit(ExerciseListLoaded(exercises, query: event.query));
    } catch (e) {
      emit(ExerciseListError(e.toString()));
    }
  }

  Future<void> _onLoadDetail(
    LoadExerciseDetail event,
    Emitter<ExerciseLibraryState> emit,
  ) async {
    emit(ExerciseDetailLoading());
    try {
      final exercise = await _service.getExerciseDetail(event.id);
      emit(ExerciseDetailLoaded(exercise));
    } catch (e) {
      emit(ExerciseDetailError(e.toString()));
    }
  }
}
