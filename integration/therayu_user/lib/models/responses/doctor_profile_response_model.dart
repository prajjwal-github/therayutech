import 'package:equatable/equatable.dart';

class DoctorProfileResponseModel extends Equatable {
  final DoctorBasicModel basicDetails;

  final int patientCount;
  final int? experience;
  final double rating;

  final List<String> education;
  final List<ClinicModel> clinics;
  final LicenseModel? license;
  final List<String>? languages;
  final List<ReviewModel> reviews;

  const DoctorProfileResponseModel({
    required this.basicDetails,
    required this.patientCount,
    required this.experience,
    required this.rating,
    required this.education,
    required this.clinics,
    required this.license,
    required this.languages,
    required this.reviews,
  });

  factory DoctorProfileResponseModel.fromJson(Map<String, dynamic> json) {
    final basic = json['basicDetails'] != null
        ? DoctorBasicModel.fromJson(json['basicDetails'])
        : const DoctorBasicModel(
            doctorId: 0, fullName: '', specialisation: '',
            qualification: '', experience: 0, profilePic: '',
            isVerified: false, fees: 0.0);

    // Backend can return the same clinic more than once (a join multiplies
    // rows) — de-duplicate by clinicId (falling back to name+address).
    final seenClinics = <String>{};
    final dedupedClinics = <ClinicModel>[];
    for (final e in (json['clinics'] as List? ?? [])) {
      final c = ClinicModel.fromJson(e);
      final key = '${c.clinicId}';
      if (seenClinics.add(key)) dedupedClinics.add(c);
    }

    return DoctorProfileResponseModel(
      basicDetails: basic,
      patientCount: json['patientCount'] as int? ?? 0,
      // Top-level experience is often null; fall back to basicDetails.
      experience: (json['experience'] as int?) ??
          (basic.experience > 0 ? basic.experience : null),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      education: (json['education'] as List? ?? []).map((e) => e.toString()).toList(),
      clinics: dedupedClinics,
      license: json['license'] != null
          ? LicenseModel.fromJson(json['license'])
          : null,
      languages: json['languages'] != null
          ? (json['languages'] as List).map((e) => e.toString()).toList()
          : null,
      reviews: (json['reviews'] as List? ?? [])
          .map((e) => ReviewModel.fromJson(e))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
    basicDetails,
    patientCount,
    experience,
    rating,
    education,
    clinics,
    license,
    languages,
    reviews,
  ];
}

class DoctorBasicModel extends Equatable {
  final int doctorId;
  final String fullName;
  final String specialisation;
  final String qualification;
  final int experience;
  final String profilePic;
  final bool isVerified;
  final double fees;
  final double? onlineFees;
  final double? offlineFees;

  const DoctorBasicModel({
    required this.doctorId,
    required this.fullName,
    required this.specialisation,
    required this.qualification,
    required this.experience,
    required this.profilePic,
    required this.isVerified,
    required this.fees,
    this.onlineFees,
    this.offlineFees,
  });

  /// Fee for a given mode, falling back to the legacy single fee.
  double feeFor({required bool online}) {
    final f = online ? onlineFees : offlineFees;
    return (f != null && f > 0) ? f : fees;
  }

  factory DoctorBasicModel.fromJson(Map<String, dynamic> json) {
    return DoctorBasicModel(
      doctorId: json['doctorId'] ?? 0,
      fullName: json['fullName'] ?? '',
      specialisation: json['specialisation'] ?? '',
      qualification: json['qualification'] ?? '',
      experience: json['experience'] ?? 0,
      profilePic: json['profilePic'] ?? '',
      isVerified: json['isVerified'] ?? false,
      fees: (json['fees'] as num?)?.toDouble() ?? 0.0,
      onlineFees: (json['onlineFees'] as num?)?.toDouble(),
      offlineFees: (json['offlineFees'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [
    doctorId,
    fullName,
    specialisation,
    qualification,
    experience,
    profilePic,
    isVerified,
    fees,
    onlineFees,
    offlineFees,
  ];
}

class LicenseModel extends Equatable {
  final String? licenseNumber;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final String? issuingAuthority;
  final String? qualification;

  const LicenseModel({
    this.licenseNumber,
    this.issueDate,
    this.expiryDate,
    this.issuingAuthority,
    this.qualification,
  });

  factory LicenseModel.fromJson(Map<String, dynamic> json) {
    return LicenseModel(
      licenseNumber: json['licenseNumber'] as String?,
      issueDate: _parseDate(json['issueDate']),
      expiryDate: _parseDate(json['expiryDate']),
      issuingAuthority: json['issuingAuthority'] as String?,
      qualification: json['qualification'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'licenseNumber': licenseNumber,
      'issueDate': issueDate?.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'issuingAuthority': issuingAuthority,
      'qualification': qualification,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    licenseNumber,
    issueDate,
    expiryDate,
    issuingAuthority,
    qualification,
  ];
}

class ClinicModel extends Equatable {
  final int clinicId;
  final String name;
  final String type;
  final String phone;
  final String email;
  final String address;

  const ClinicModel({
    required this.clinicId,
    required this.name,
    required this.type,
    required this.phone,
    required this.email,
    required this.address,
  });

  @override
  List<Object?> get props => [clinicId, name, type, phone, email, address];

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      clinicId: json['clinicId'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }
}

class ReviewModel extends Equatable {
  final String userName;
  final String comment;
  final double rating;

  const ReviewModel({
    required this.userName,
    required this.comment,
    required this.rating,
  });

  @override
  List<Object?> get props => [userName, comment, rating];

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      userName: json['userName'] as String? ?? '',
      comment: json['comment'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
