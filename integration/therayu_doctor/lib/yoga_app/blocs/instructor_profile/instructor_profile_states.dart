import 'package:equatable/equatable.dart';

abstract class InstructorProfileState extends Equatable {
  const InstructorProfileState();

  @override
  List<Object> get props => [];
}

class InstructorProfileLoading extends InstructorProfileState {}

class InstructorProfileLoaded extends InstructorProfileState {
  final Map<String, dynamic> profileData;
  final Map<String, dynamic> financeData;
  final List<Map<String, dynamic>> suggestions;

  const InstructorProfileLoaded({
    required this.profileData,
    required this.financeData,
    required this.suggestions,
  });

  @override
  List<Object> get props => [profileData, financeData, suggestions];
}

class InstructorProfileError extends InstructorProfileState {
  final String message;

  const InstructorProfileError(this.message);

  @override
  List<Object> get props => [message];
}
