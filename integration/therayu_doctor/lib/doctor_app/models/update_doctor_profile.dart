import 'dart:io';

class UpdateDoctorProfileData {
  // Personal Details
  final File? profilePic;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final DateTime? dob;
  final String? gender;
  final String? about;

  // Professional Details
  final String? speciality;
  final String? panCardNumber;
  final String? languagesSpoken;
  final String? experience;
  final String? qualification;
  final String? college;

  // affiliations Details
  final List<Affiliation>? affiliations;

  // Registration Details
  final String? registrationNumber;
  final String? registrationCouncil;
  final String? registrationYear;

  // Payment and Bank Details
  final String? accountHolder;
  final String? accountNumber;
  final String? ifsc;

  UpdateDoctorProfileData({
    this.profilePic,
    this.firstName,
    this.middleName,
    this.lastName,
    this.dob,
    this.gender,
    this.about,

    this.speciality,
    this.panCardNumber,
    this.languagesSpoken,
    this.experience,
    this.qualification,
    this.college,

    this.affiliations,

    this.registrationNumber,
    this.registrationCouncil,
    this.registrationYear,

    this.accountHolder,
    this.accountNumber,
    this.ifsc,
  });

  UpdateDoctorProfileData copyWith({UpdateDoctorProfileData? data}) {
    return UpdateDoctorProfileData(
      profilePic: data?.profilePic ?? profilePic,
      firstName: data?.firstName ?? firstName,
      middleName: data?.middleName ?? middleName,
      lastName: data?.lastName ?? lastName,
      dob: data?.dob ?? dob,
      gender: data?.gender ?? gender,
      about: data?.about ?? about,
      speciality: data?.speciality ?? speciality,
      panCardNumber: data?.panCardNumber ?? panCardNumber,
      languagesSpoken: data?.languagesSpoken ?? languagesSpoken,
      experience: data?.experience ?? experience,
      qualification: data?.qualification ?? qualification,
      college: data?.college ?? college,
      affiliations: data?.affiliations ?? affiliations,
      registrationNumber: data?.registrationNumber ?? registrationNumber,
      registrationCouncil: data?.registrationCouncil ?? registrationCouncil,
      registrationYear: data?.registrationYear ?? registrationYear,
      accountHolder: data?.accountHolder ?? accountHolder,
      accountNumber: data?.accountNumber ?? accountNumber,
      ifsc: data?.ifsc ?? ifsc,
    );
  }

  @override
  String toString() {
    return '''UpdateDoctorProfileData(
    profilePic: $profilePic,
    firstName: $firstName,
    middleName: $middleName,
    lastName: $lastName,
    gender: $gender,
    dob: $dob,
    speciality: $speciality,
    panCardNumber: $panCardNumber,
    languagesSpoken: $languagesSpoken,
    experience: $experience,
    qualification: $qualification,
    affiliations: $affiliations,
    registrationNumber: $registrationNumber,
    registrationCouncil: $registrationCouncil,
    registrationYear: $registrationYear,
    accountHolder: $accountHolder,
    accountNumber: $accountNumber,
    ifsc: $ifsc,
  )''';
  }
}

class Affiliation {
  final int id;
  final String name;
  final String city;

  Affiliation({required this.id, required this.name, required this.city});

  factory Affiliation.fromJson(Map<String, dynamic> json) {
    return Affiliation(
      id: json['id'] as int,
      name: json['name'] as String,
      city: json['city'] as String,
    );
  }
}
