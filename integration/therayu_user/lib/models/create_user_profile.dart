import 'package:equatable/equatable.dart';

class UserProfileData extends Equatable {
  // Step 1 - Personal Information
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final DateTime? dob;
  final String? gender;
  final String? occupation;

  // Step 2 - Contact Information
  final String? addressLine1;
  final String? addressLine2;
  final int? cityId;
  final String? pincode;

  // Step 3 - Medical Background / Lifestyle
  final String? bloodGroup;
  final double? heightCm;
  final double? weightKg;
  final double? bmi;
  final String? currentMedication;
  final String? pastSurgeries;

  // Transient: local path of the photo picked during registration. Not sent in
  // toJson (the profile is created first, then this file is uploaded separately
  // via the profile-pic endpoint). Kept here so it survives step navigation.
  final String? localImagePath;

  const UserProfileData({
    this.firstName,
    this.middleName,
    this.lastName,
    this.dob,
    this.gender,
    this.occupation,
    this.addressLine1,
    this.addressLine2,
    this.cityId,
    this.pincode,
    this.bloodGroup,
    this.heightCm,
    this.weightKg,
    this.bmi,
    this.currentMedication,
    this.pastSurgeries,
    this.localImagePath,
  });

  UserProfileData copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    DateTime? dob,
    String? gender,
    String? occupation,
    String? addressLine1,
    String? addressLine2,
    int? cityId,
    String? pincode,
    String? bloodGroup,
    double? heightCm,
    double? weightKg,
    double? bmi,
    String? currentMedication,
    String? pastSurgeries,
    String? localImagePath,
  }) {
    return UserProfileData(
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      occupation: occupation ?? this.occupation,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      cityId: cityId ?? this.cityId,
      pincode: pincode ?? this.pincode,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bmi: bmi ?? this.bmi,
      currentMedication: currentMedication ?? this.currentMedication,
      pastSurgeries: pastSurgeries ?? this.pastSurgeries,
      localImagePath: localImagePath ?? this.localImagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'dob': dob?.toIso8601String(),
      'sex': gender,
      'occupation': occupation,
      'bloodGroup': bloodGroup,
      if (heightCm != null) 'height': heightCm!.round(),
      if (weightKg != null) 'weight': weightKg!.round(),
      if (currentMedication != null && currentMedication!.isNotEmpty)
        'currentMedication': currentMedication,
      if (pastSurgeries != null && pastSurgeries!.isNotEmpty)
        'pastSurgeries': pastSurgeries,
      'profilePictureUrl': null,
      'address': {
        'addressLine1': addressLine1,
        'addressLine2': addressLine2,
        'cityId': cityId,
        'pincode': pincode,
      },
    };
  }

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      firstName: json['firstName'] as String?,
      middleName: json['middleName'] as String?,
      lastName: json['lastName'] as String?,
      dob: json['dob'] as DateTime?,
      gender: json['sex'] as String?,
      occupation: json['occupation'] as String?,
      bloodGroup: json['bloodGroup'] as String?,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      cityId: json['cityId'] as int?,
      pincode: json['pincode'] as String?,
      heightCm: (json['height'] as num?)?.toDouble(),
      weightKg: (json['weight'] as num?)?.toDouble(),
    );
  }

  String? get fullName {
    final names = [firstName, middleName, lastName]
        .where((n) => n != null && n.isNotEmpty)
        .toList();
    return names.isEmpty ? null : names.join(' ');
  }

  @override
  List<Object?> get props => [
    firstName, middleName, lastName, dob, gender, occupation,
    addressLine1, addressLine2, cityId, pincode,
    bloodGroup, heightCm, weightKg, bmi, currentMedication, pastSurgeries,
    localImagePath,
  ];
}
