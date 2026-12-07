import 'package:equatable/equatable.dart';

abstract class InstructorProfileEvent extends Equatable {
  const InstructorProfileEvent();

  @override
  List<Object> get props => [];
}

class LoadInstructorProfile extends InstructorProfileEvent {}
