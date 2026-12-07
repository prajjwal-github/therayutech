import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';

abstract class PhysioProfileState {
  const PhysioProfileState();
}

class PhysioProfileInitial extends PhysioProfileState {
  const PhysioProfileInitial();
}

class PhysioProfileLoading extends PhysioProfileState {
  const PhysioProfileLoading();
}

class PhysioProfileLoaded extends PhysioProfileState {
  PhysioProfile profileData;
  PhysioProfileLoaded({required this.profileData});
}

class PhysioProfileError extends PhysioProfileState {
  final String message;
  const PhysioProfileError(this.message);
}

class PhysioProfileSaveSuccess extends PhysioProfileState {
  const PhysioProfileSaveSuccess();
}

class PhysioProfileSaveError extends PhysioProfileState {
  const PhysioProfileSaveError();
}
