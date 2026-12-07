import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/responses/doctor_availability_model.dart';
import 'package:therayu_user/models/responses/doctor_profile_response_model.dart';

abstract class DoctorState extends Equatable {
  const DoctorState();
  @override
  List<Object?> get props => [];
}

class DoctorInitial extends DoctorState {}

class DoctorLoading extends DoctorState {}

class DoctorLoaded extends DoctorState {
  final DoctorProfileResponseModel doctorDetails;

  const DoctorLoaded({required this.doctorDetails});
  @override
  List<Object?> get props => [doctorDetails];
}

class DoctorError extends DoctorState {
  final String message;
  const DoctorError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Availability States ──────────────────────────────────────────────────────

class DoctorAvailabilityLoading extends DoctorState {}

class DoctorAvailabilityLoaded extends DoctorState {
  final List<DoctorAvailabilityModel> doctorAvailability;

  const DoctorAvailabilityLoaded({required this.doctorAvailability});

  @override
  List<Object?> get props => [doctorAvailability];
}

class DoctorAvailabilityError extends DoctorState {
  final String message;
  const DoctorAvailabilityError(this.message);
  @override
  List<Object?> get props => [message];
}
