import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';

abstract class UpdateDoctorProfileEvent extends Equatable {
  const UpdateDoctorProfileEvent();

  @override
  List<Object?> get props => [];
}

class UpdatePersonalDetails extends UpdateDoctorProfileEvent {
  final UpdateDoctorProfileData data;
  const UpdatePersonalDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdateProfessionalDetails extends UpdateDoctorProfileEvent {
  final UpdateDoctorProfileData data;
  const UpdateProfessionalDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdateClinicsDetails extends UpdateDoctorProfileEvent {
  final UpdateDoctorProfileData data;
  const UpdateClinicsDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdateRegistrationDetails extends UpdateDoctorProfileEvent {
  final UpdateDoctorProfileData data;
  const UpdateRegistrationDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdatePaymentAndBankDetails extends UpdateDoctorProfileEvent {
  final UpdateDoctorProfileData data;
  const UpdatePaymentAndBankDetails(this.data);

  @override
  List<Object?> get props => [data];
}

/// Loads the doctor's saved profile into the flow so editing pre-fills every
/// step (previously all steps started blank on re-entry).
class LoadExistingProfile extends UpdateDoctorProfileEvent {
  const LoadExistingProfile();
}

class GoToStep extends UpdateDoctorProfileEvent {
  final int stepIndex;
  const GoToStep(this.stepIndex);

  @override
  List<Object?> get props => [stepIndex];
}

class SendDataToServer extends UpdateDoctorProfileEvent {
  final UpdateDoctorProfileData? data;
  const SendDataToServer({this.data});
}
