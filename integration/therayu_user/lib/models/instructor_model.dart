import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/overview/education_model.dart';
import 'package:therayu_user/models/overview/experience_model.dart';
import 'package:therayu_user/models/overview/licensing_model.dart';
import 'package:therayu_user/models/overview/class_model.dart';

class InstructorModel extends Equatable {
  final String id;
  final String firstName;
  final String middleName;
  final String lastName;
  final String profileImage;

  final int experienceYears;
  final double rating;
  final int totalStudents;

  final String bio;
  final List<String> specializations; // Yoga, Physio, Rehab
  final List<String> certificates;

  final List<ExperienceModel> experiences;
  final List<ClassModel> classes;
  final List<EducationModel> educations;
  final List<LicensingModel> licenses;

  final bool isVerified;

  const InstructorModel({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.profileImage,
    required this.bio,
    required this.experienceYears,
    required this.rating,
    required this.totalStudents,
    required this.specializations,
    required this.certificates,

    required this.experiences,
    required this.classes,
    required this.educations,
    required this.licenses,

    required this.isVerified,
  });

  factory InstructorModel.fromJson(Map<String, dynamic> json) {
    return InstructorModel(
      id: (json['id'] ?? '').toString(),
      firstName: json['firstName'] as String? ?? '',
      middleName: json['middleName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      profileImage: json['profileImage'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      experienceYears: json['experienceYears'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalStudents: json['totalStudents'] as int? ?? 0,
      specializations: (json['specializations'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      certificates: (json['certificates'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      experiences: (json['experiences'] as List? ?? [])
          .map((e) => ExperienceModel.fromJson(e))
          .toList(),
      classes: (json['classes'] as List? ?? [])
          .map((e) => ClassModel.fromJson(e))
          .toList(),
      isVerified: json['isVerified'] as bool? ?? false,
      educations: [],
      licenses: [],
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    middleName,
    lastName,
    profileImage,
    bio,
    experienceYears,
    rating,
    totalStudents,
    specializations,
    certificates,

    experiences,
    classes,
    educations,
    licenses,

    isVerified,
  ];
}
