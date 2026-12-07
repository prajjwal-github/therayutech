import 'package:therayu_doctor/doctor_app/models/exercise/exercise_model.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/meditation_model.dart';

class ExerciseLibraryState {
  final List<ExerciseModel> allExercises;
  final List<ExerciseModel> filteredExercises;
  final List<MeditationModel> allMeditations;
  final List<MeditationModel> filteredMeditations;
  final bool isExercisesLoading;
  final bool isMeditationsLoading;
  final String? error;
  final String? selectedCategory;
  final String? selectedBodyPart;
  final String selectedMeditationType;
  final Set<String> selectedExerciseIds;
  final String searchQuery;

  const ExerciseLibraryState({
    this.allExercises = const [],
    this.filteredExercises = const [],
    this.allMeditations = const [],
    this.filteredMeditations = const [],
    this.isExercisesLoading = false,
    this.isMeditationsLoading = false,
    this.error,
    this.selectedCategory,
    this.selectedBodyPart,
    this.selectedMeditationType = 'Pranayama',
    this.selectedExerciseIds = const {},
    this.searchQuery = '',
  });

  ExerciseLibraryState copyWith({
    List<ExerciseModel>? allExercises,
    List<ExerciseModel>? filteredExercises,
    List<MeditationModel>? allMeditations,
    List<MeditationModel>? filteredMeditations,
    bool? isExercisesLoading,
    bool? isMeditationsLoading,
    String? error,
    String? selectedCategory,
    String? selectedBodyPart,
    String? selectedMeditationType,
    Set<String>? selectedExerciseIds,
    String? searchQuery,
    bool clearError = false,
    bool clearCategory = false,
    bool clearBodyPart = false,
  }) {
    return ExerciseLibraryState(
      allExercises: allExercises ?? this.allExercises,
      filteredExercises: filteredExercises ?? this.filteredExercises,
      allMeditations: allMeditations ?? this.allMeditations,
      filteredMeditations: filteredMeditations ?? this.filteredMeditations,
      isExercisesLoading: isExercisesLoading ?? this.isExercisesLoading,
      isMeditationsLoading: isMeditationsLoading ?? this.isMeditationsLoading,
      error: clearError ? null : error ?? this.error,
      selectedCategory: clearCategory ? null : selectedCategory ?? this.selectedCategory,
      selectedBodyPart: clearBodyPart ? null : selectedBodyPart ?? this.selectedBodyPart,
      selectedMeditationType: selectedMeditationType ?? this.selectedMeditationType,
      selectedExerciseIds: selectedExerciseIds ?? this.selectedExerciseIds,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  // Return only exercises selected from the exercise tab (not meditation)
  List<ExerciseModel> get selectedExercises => allExercises
      .where((e) => selectedExerciseIds.contains('exercise:${e.id}'))
      .toList();

  List<MeditationModel> get selectedMeditations => allMeditations
      .where((m) => selectedExerciseIds.contains('meditation:${m.id}'))
      .toList();
}
