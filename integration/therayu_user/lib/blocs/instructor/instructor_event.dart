import 'package:equatable/equatable.dart';

abstract class InstructorEvent extends Equatable {
  const InstructorEvent();
  @override
  List<Object?> get props => [];
}

class LoadInstructor extends InstructorEvent {
  final String instructorId;

  const LoadInstructor(this.instructorId);

  @override
  List<Object?> get props => [instructorId];
}
