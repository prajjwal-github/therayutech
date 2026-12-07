import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/exercise/exercise_library_model.dart';

abstract class ExerciseLibraryState extends Equatable {
  const ExerciseLibraryState();
  @override
  List<Object?> get props => [];
}

class ExerciseLibraryInitial extends ExerciseLibraryState {}

class ExerciseListLoading extends ExerciseLibraryState {}

class ExerciseListLoaded extends ExerciseLibraryState {
  final List<ExerciseLibraryModel> exercises;
  final String query;
  const ExerciseListLoaded(this.exercises, {this.query = ''});
  @override
  List<Object?> get props => [exercises, query];
}

class ExerciseListError extends ExerciseLibraryState {
  final String message;
  const ExerciseListError(this.message);
  @override
  List<Object?> get props => [message];
}

class ExerciseDetailLoading extends ExerciseLibraryState {}

class ExerciseDetailLoaded extends ExerciseLibraryState {
  final ExerciseLibraryModel exercise;
  const ExerciseDetailLoaded(this.exercise);
  @override
  List<Object?> get props => [exercise];
}

class ExerciseDetailError extends ExerciseLibraryState {
  final String message;
  const ExerciseDetailError(this.message);
  @override
  List<Object?> get props => [message];
}
