import 'dart:io';

import 'package:equatable/equatable.dart';

enum InstructorCategory { YOGA, MEDITATION, YOGA_AND_MEDITATION }

class YogaProfileData extends Equatable {
  // Personal Details
  final File? profilePic;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final DateTime? dob;
  final String? email;
  final String? gender;

  // Professional Details
  final List<String>? speciality;
  final String? aboutMe;
  final List<String>? languagesSpoken;
  final InstructorCategory? category;

  // Payment and Bank Details
  final String? accountHolder;
  final String? accountNumber;
  final String? ifsc;
  final String? panCardNumber;

  const YogaProfileData({
    this.profilePic,
    this.firstName,
    this.middleName,
    this.lastName,
    this.dob,
    this.email,
    this.gender,

    this.speciality,
    this.aboutMe,
    this.languagesSpoken,

    this.category,

    this.panCardNumber,

    this.accountHolder,
    this.accountNumber,
    this.ifsc,
  });

  @override
  List<Object?> get props => [
    profilePic,
    firstName,
    middleName,
    lastName,
    dob,
    email,
    gender,

    speciality,
    aboutMe,
    languagesSpoken,

    category,

    panCardNumber,

    accountHolder,
    accountNumber,
    ifsc,
  ];

  YogaProfileData copyWith({YogaProfileData? data}) {
    return YogaProfileData(
      profilePic: data?.profilePic ?? profilePic,
      firstName: data?.firstName ?? firstName,
      middleName: data?.middleName ?? middleName,
      lastName: data?.lastName ?? lastName,
      dob: data?.dob ?? dob,
      email: data?.email ?? email,
      gender: data?.gender ?? gender,
      speciality: data?.speciality ?? speciality,
      aboutMe: data?.aboutMe ?? aboutMe,
      languagesSpoken: data?.languagesSpoken ?? languagesSpoken,
      category: data?.category ?? category,
      panCardNumber: data?.panCardNumber ?? panCardNumber,
      accountHolder: data?.accountHolder ?? accountHolder,
      accountNumber: data?.accountNumber ?? accountNumber,
      ifsc: data?.ifsc ?? ifsc,
    );
  }

  /// Convert YogaProfileData to JSON following InstructorDTO structure
  /// Only includes fields that exist in YogaProfileData
  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'gender': gender,
      'dateOfBirth': dob?.toIso8601String(),
      'email': email,
      'specializations': speciality?.join(', '),
      'bio': aboutMe,
      'languagesSpoken': languagesSpoken?.join(', '),
      'category': category?.name,
      'panNumber': panCardNumber,
      'bankDetails': {
        'accountHolder': accountHolder,
        'accountNumber': accountNumber,
        'ifsc': ifsc,
      },
    };
  }
}
