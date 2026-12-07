import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';

abstract class PhysioProfileEvent {
  const PhysioProfileEvent();
}

class LoadPhysioProfile extends PhysioProfileEvent {
  const LoadPhysioProfile();
}

class UpdateProfile extends PhysioProfileEvent {
  final UpdateDoctorProfileData data;
  const UpdateProfile(this.data);
}
