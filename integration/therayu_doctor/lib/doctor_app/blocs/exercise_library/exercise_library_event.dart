abstract class ExerciseLibraryEvent {}

class LoadExercisesEvent extends ExerciseLibraryEvent {
  final bool mine; // true = only this doctor's exercises
  LoadExercisesEvent({this.mine = false});
}

class LoadMeditationsEvent extends ExerciseLibraryEvent {}

class FilterExercisesByCategoryEvent extends ExerciseLibraryEvent {
  final String? category; // null means "All"
  FilterExercisesByCategoryEvent(this.category);
}

class FilterExercisesByBodyPartEvent extends ExerciseLibraryEvent {
  final String? bodyPart; // null means "All"
  FilterExercisesByBodyPartEvent(this.bodyPart);
}

class FilterMeditationsByTypeEvent extends ExerciseLibraryEvent {
  final String type; // "Pranayama" or "Asana"
  FilterMeditationsByTypeEvent(this.type);
}

class ToggleExerciseSelectionEvent extends ExerciseLibraryEvent {
  final String exerciseId;
  ToggleExerciseSelectionEvent(this.exerciseId);
}

class ClearSelectionEvent extends ExerciseLibraryEvent {}

class SearchExercisesEvent extends ExerciseLibraryEvent {
  final String query;
  SearchExercisesEvent(this.query);
}
