import 'package:flutter/material.dart';
import 'package:therayu_user/models/create_user_profile.dart';

abstract class PatientProfileEvent {}

// Step 1 - Personal Information
class UpdatePersonalInfo extends PatientProfileEvent {
  final UserProfileData personalData;
  UpdatePersonalInfo(this.personalData);
}

// Step 2 - Contact Information
class UpdateContactInfo extends PatientProfileEvent {
  final UserProfileData contactData;
  UpdateContactInfo(this.contactData);
}

// Step 3 - Medical Background
class UpdateMedicalInfo extends PatientProfileEvent {
  final UserProfileData medicalData;
  UpdateMedicalInfo(this.medicalData);
}

// Navigation
class GoToStep extends PatientProfileEvent {
  final int stepIndex;
  GoToStep(this.stepIndex);
}

// Profile Image
class UpdateProfileImage extends PatientProfileEvent {
  final String imagePath;
  UpdateProfileImage(this.imagePath);
}

// Submit Profile
class SubmitProfile extends PatientProfileEvent {
  final BuildContext context;

  SubmitProfile({required this.context});
}
