import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';

abstract class PatientProfileState extends Equatable {
  const PatientProfileState();

  @override
  List<Object?> get props => [];
}

class PatientProfileInitial extends PatientProfileState {}

class PatientProfileLoading extends PatientProfileState {}

class PatientProfileLoaded extends PatientProfileState {
  final PatientProfileModel profile;

  const PatientProfileLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

class PatientProfileError extends PatientProfileState {
  final String message;

  const PatientProfileError(this.message);

  @override
  List<Object?> get props => [message];
}
