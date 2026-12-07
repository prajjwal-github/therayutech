import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/meditation_model.dart';
import 'package:therayu_doctor/services/exercise_service.dart';
import 'exercise_library_event.dart';
import 'exercise_library_state.dart';

class ExerciseLibraryBloc extends Bloc<ExerciseLibraryEvent, ExerciseLibraryState> {
  final ExerciseService _service = ExerciseService();

  ExerciseLibraryBloc() : super(const ExerciseLibraryState()) {
    on<LoadExercisesEvent>(_onLoadExercises);
    on<LoadMeditationsEvent>(_onLoadMeditations);
    on<FilterExercisesByCategoryEvent>(_onFilterByCategory);
    on<FilterExercisesByBodyPartEvent>(_onFilterByBodyPart);
    on<FilterMeditationsByTypeEvent>(_onFilterMeditationsByType);
    on<ToggleExerciseSelectionEvent>(_onToggleSelection);
    on<ClearSelectionEvent>(_onClearSelection);
    on<SearchExercisesEvent>(_onSearch);
  }

  Future<void> _onLoadExercises(LoadExercisesEvent event, Emitter<ExerciseLibraryState> emit) async {
    emit(state.copyWith(isExercisesLoading: true, clearError: true));
    try {
      final exercises = await _service.fetchExercises(mine: event.mine);
      emit(state.copyWith(
        isExercisesLoading: false,
        allExercises: exercises,
        filteredExercises: exercises,
      ));
    } catch (e) {
      emit(state.copyWith(isExercisesLoading: false, error: e.toString()));
    }
  }

  Future<void> _onLoadMeditations(LoadMeditationsEvent event, Emitter<ExerciseLibraryState> emit) async {
    emit(state.copyWith(isMeditationsLoading: true, clearError: true));
    try {
      final meditations = await _service.fetchMeditations();
      final filtered = _filterByType(meditations, state.selectedMeditationType);
      emit(state.copyWith(
        isMeditationsLoading: false,
        allMeditations: meditations,
        filteredMeditations: filtered,
      ));
    } catch (e) {
      emit(state.copyWith(isMeditationsLoading: false, error: e.toString()));
    }
  }

  void _onFilterByCategory(FilterExercisesByCategoryEvent event, Emitter<ExerciseLibraryState> emit) {
    final category = event.category;
    final filtered = (category == null || category == 'All')
        ? state.allExercises
        : state.allExercises.where((e) {
            final conditions = e.conditions?.toLowerCase() ?? '';
            return conditions.contains(category.toLowerCase());
          }).toList();
    emit(state.copyWith(
      filteredExercises: filtered,
      selectedCategory: category,
      clearCategory: category == null,
    ));
  }

  void _onFilterByBodyPart(FilterExercisesByBodyPartEvent event, Emitter<ExerciseLibraryState> emit) {
    final bodyPart = event.bodyPart;
    final filtered = (bodyPart == null)
        ? state.allExercises
        : state.allExercises.where((e) {
            final bodyPartField = (e.conditions ?? '').toLowerCase();
            return bodyPartField.contains(bodyPart.toLowerCase());
          }).toList();
    emit(state.copyWith(
      filteredExercises: filtered,
      selectedBodyPart: bodyPart,
      clearBodyPart: bodyPart == null,
    ));
  }

  void _onFilterMeditationsByType(FilterMeditationsByTypeEvent event, Emitter<ExerciseLibraryState> emit) {
    final filtered = _filterByType(state.allMeditations, event.type);
    emit(state.copyWith(
      selectedMeditationType: event.type,
      filteredMeditations: filtered,
    ));
  }

  void _onToggleSelection(ToggleExerciseSelectionEvent event, Emitter<ExerciseLibraryState> emit) {
    final updated = Set<String>.from(state.selectedExerciseIds);
    if (updated.contains(event.exerciseId)) {
      updated.remove(event.exerciseId);
    } else {
      updated.add(event.exerciseId);
    }
    emit(state.copyWith(selectedExerciseIds: updated));
  }

  void _onClearSelection(ClearSelectionEvent event, Emitter<ExerciseLibraryState> emit) {
    emit(state.copyWith(selectedExerciseIds: {}));
  }

  void _onSearch(SearchExercisesEvent event, Emitter<ExerciseLibraryState> emit) {
    final q = event.query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? state.allExercises
        : state.allExercises.where((e) {
            final name = e.name.toLowerCase();
            final conditions = (e.conditions ?? '').toLowerCase();
            return name.contains(q) || conditions.contains(q);
          }).toList();
    emit(state.copyWith(filteredExercises: filtered, searchQuery: event.query));
  }

  List<MeditationModel> _filterByType(List<MeditationModel> all, String type) {
    return all.where((m) => (m.type ?? '').toLowerCase() == type.toLowerCase()).toList();
  }
}
