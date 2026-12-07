import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/course_model.dart';
import 'package:therayu_user/models/instructor_model.dart';
import 'package:therayu_user/models/review_model.dart';

class InstructorState extends Equatable {
  const InstructorState();
  @override
  List<Object?> get props => [];
}

class InstructorInitial extends InstructorState {}

class InstructorLoading extends InstructorState {}

class InstructorLoaded extends InstructorState {
  final InstructorModel instructor;
  final List<CourseModel> courses;
  final List<ReviewModel> reviews;

  const InstructorLoaded({
    required this.instructor,
    required this.courses,
    required this.reviews,
  });

  @override
  List<Object?> get props => [instructor, courses, reviews];
}

class InstructorError extends InstructorState {
  final String message;

  const InstructorError(this.message);

  @override
  List<Object?> get props => [message];
}
