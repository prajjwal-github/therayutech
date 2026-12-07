import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';

abstract class UpdateDoctorProfileState extends Equatable {
  const UpdateDoctorProfileState();

  @override
  List<Object?> get props => [];
}

class UpdateDoctorProfileLoading extends UpdateDoctorProfileState {}

class UpdateDoctorProfileLoaded extends UpdateDoctorProfileState {
  final int stepIndex;
  final UpdateDoctorProfileData data;

  const UpdateDoctorProfileLoaded({
    required this.stepIndex,
    required this.data,
  });

  UpdateDoctorProfileLoaded copyWith({
    int? stepIndex,
    UpdateDoctorProfileData? data,
  }) {
    return UpdateDoctorProfileLoaded(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }

  @override
  List<Object?> get props => [stepIndex, data];
}

class UpdateDoctorProfileError extends UpdateDoctorProfileState {
  final String message;

  const UpdateDoctorProfileError({required this.message});

  @override
  List<Object?> get props => [message];
}

class UpdateDoctorProfileSaved extends UpdateDoctorProfileState {
  const UpdateDoctorProfileSaved();
}
