import 'package:therayu_user/models/user_profile/doctor_diagnosis_model.dart';
import 'package:therayu_user/models/user_profile/medical_report_model.dart';
import 'package:therayu_user/models/user_profile/personal_profile_model.dart';
import 'package:therayu_user/models/user_profile/progress_model.dart';
import 'package:therayu_user/models/user_profile/treatment_plan_model.dart';

class UserProfileModel {
  final String? id;
  final String? profileUrl;
  final String? name;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? gender;
  final String? occupation;
  final String? bloodGroup;
  final DateTime? dob;
  final String? address;
  final String? addressLine1;
  final int? cityId;
  final String? pincode;
  final double? height;
  final double? weight;
  final int? age;
  final double? bmi;

  // notification / app settings
  final bool? notificationsEnabled;
  final bool? appointmentReminders;
  final bool? sessionReminders;
  final String? language;

  final PersonalProfileModel? personalProfile;
  final DoctorDiagnosisModel? doctorDiagnosisModel;
  final TreatmentPlanModel? treatmentPlanModel;
  final List<MedicalReportModel>? diagnosticReports;
  final List<MedicalReportModel>? clinicalTest;
  final ProgressModel? progressModel;

  UserProfileModel({
    this.id,
    this.profileUrl,
    this.name,
    this.firstName,
    this.middleName,
    this.lastName,
    this.gender,
    this.occupation,
    this.bloodGroup,
    this.dob,
    this.address,
    this.addressLine1,
    this.cityId,
    this.pincode,
    this.height,
    this.weight,
    this.age,
    this.bmi,
    this.notificationsEnabled,
    this.appointmentReminders,
    this.sessionReminders,
    this.language,

    this.personalProfile,
    this.doctorDiagnosisModel,
    this.treatmentPlanModel,
    this.diagnosticReports,
    this.clinicalTest,
    this.progressModel,
  });
}
