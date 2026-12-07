import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/create_user_profile.dart';

abstract class PatientProfileState extends Equatable {
  const PatientProfileState();

  @override
  List<Object> get props => [];
}

class PatientProfileInitial extends PatientProfileState {}

class PatientProfileLoading extends PatientProfileState {}

class PatientProfileLoaded extends PatientProfileState {
  final int stepIndex;
  final UserProfileData data;

  const PatientProfileLoaded({required this.stepIndex, required this.data});

  @override
  List<Object> get props => [stepIndex, data];

  PatientProfileLoaded copyWith({int? stepIndex, UserProfileData? data}) {
    return PatientProfileLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }
}

class PatientProfileError extends PatientProfileState {
  final String message;
  const PatientProfileError({required this.message});

  @override
  List<Object> get props => [message];
}

class PatientProfileSubmitted extends PatientProfileState {
  final String data;
  const PatientProfileSubmitted({required this.data});

  @override
  List<Object> get props => [data];
}
