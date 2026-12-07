import 'package:therayu_user/models/overview/clinic_model.dart';
import 'package:therayu_user/models/overview/education_model.dart';
import 'package:therayu_user/models/overview/experience_model.dart';
import 'package:therayu_user/models/overview/licensing_model.dart';

class DoctorModel {
  // personal
  final String id;
  final String firstName;
  final String middleName;
  final String lastName;
  final String aboutMe;

  // professional
  final String speciality;
  final int noOfPatients;
  final int experienceInYear;
  final double rating;
  final double? doctorFees;

  // overview
  final List<ExperienceModel> experiences;
  final List<ClinicModel> clinics;
  final List<EducationModel> educations;
  final List<LicensingModel> licenses;

  DoctorModel({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.aboutMe,
    this.speciality = "Orthopedic Physiotherapist",
    required this.noOfPatients,
    required this.experienceInYear,
    required this.rating,
    this.doctorFees,
    required this.experiences,
    required this.clinics,
    required this.educations,
    required this.licenses,
  });
}
