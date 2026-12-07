import 'package:equatable/equatable.dart';

abstract class ExerciseLibraryEvent extends Equatable {
  const ExerciseLibraryEvent();
  @override
  List<Object?> get props => [];
}

class LoadExercises extends ExerciseLibraryEvent {}

class SearchExercises extends ExerciseLibraryEvent {
  final String query;
  const SearchExercises(this.query);
  @override
  List<Object?> get props => [query];
}

class LoadExerciseDetail extends ExerciseLibraryEvent {
  final int id;
  const LoadExerciseDetail(this.id);
  @override
  List<Object?> get props => [id];
}
