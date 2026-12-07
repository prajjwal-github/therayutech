import 'package:equatable/equatable.dart';

abstract class ClinicStates extends Equatable {
  const ClinicStates();
  @override
  List<Object?> get props => [];
}

class ClinicInitial extends ClinicStates {}

class ClinicLoading extends ClinicStates {}

class ClinicLoaded extends ClinicStates {
  final List clinics;
  const ClinicLoaded(this.clinics);

  @override
  List<Object?> get props => [clinics];
}

class ClinicCreated extends ClinicStates {
  final Map<String, dynamic> clinic;
  const ClinicCreated(this.clinic);

  @override
  List<Object?> get props => [clinic];
}

class ClinicError extends ClinicStates {
  final String message;
  const ClinicError(this.message);

  @override
  List<Object?> get props => [message];
}
