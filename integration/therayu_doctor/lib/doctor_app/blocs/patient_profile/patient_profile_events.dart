import 'package:equatable/equatable.dart';

abstract class PatientProfileEvent extends Equatable {
  const PatientProfileEvent();

  @override
  List<Object> get props => [];
}

class LoadPatientProfile extends PatientProfileEvent {
  final int userId;

  const LoadPatientProfile(this.userId);

  @override
  List<Object> get props => [userId];
}
