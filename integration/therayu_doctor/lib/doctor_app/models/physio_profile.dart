import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class PhysioProfile extends Equatable {
  final int? drId;
  final String? profilePic;
  final String? fullName;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? email;
  final int? experience;
  final String? specialisation;
  final String? qualification;
  final String? college;
  final int? rating;
  final String? languagesSpoken;
  final double? doctorFees;
  final double? onlineFees;
  final double? offlineFees;
  final String? registrationNumber;
  final String? registrationCouncil;
  final String? registrationYear;
  final String? accountHolder;
  final String? accountNumber;
  final String? ifsc;
  final String? panCardNumber;
  final String? gender;
  final DateTime? dob;
  final String? about;
  final List<String> incompleteItems;
  final List<dynamic>? address;
  final List<Clinics>? clinics;
  final List<AvailableTimeSlot>? availableTimeSlot;

  const PhysioProfile({
    this.drId,
    this.profilePic,
    this.fullName,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.experience,
    this.specialisation,
    this.qualification,
    this.college,
    this.rating,
    this.languagesSpoken,
    this.doctorFees,
    this.onlineFees,
    this.offlineFees,
    this.registrationNumber,
    this.registrationCouncil,
    this.registrationYear,
    this.accountHolder,
    this.accountNumber,
    this.ifsc,
    this.panCardNumber,
    this.gender,
    this.dob,
    this.about,
    this.incompleteItems = const [],
    this.address,
    this.clinics,
    this.availableTimeSlot,
  });

  // Add factory constructor
  factory PhysioProfile.fromJson(Map<String, dynamic> json) {
    final firstName = json['firstName'] as String?;
    final middleName = json['middleName'] as String?;
    final lastName = json['lastName'] as String?;
    final nameParts = [firstName, middleName, lastName]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    return PhysioProfile(
      drId: json['drId'],
      profilePic: json['profilePic'],
      // Do not interpolate nullable values: Dart would render a missing name
      // part as the literal text "null" in the profile header.
      fullName: nameParts.isEmpty ? null : nameParts.join(' '),
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      email: json['email'],
      experience: json['experience'],
      specialisation: json['specialisation'],
      qualification: json['qualification'],
      college: json['college'],
      rating: json['rating'],
      languagesSpoken: json['languagesSpoken'],
      doctorFees: (json['doctorFees'] as num?)?.toDouble(),
      onlineFees: (json['onlineFees'] as num?)?.toDouble(),
      offlineFees: (json['offlineFees'] as num?)?.toDouble(),
      registrationNumber: json['registrationNumber'] as String?,
      registrationCouncil: json['registrationCouncil'] as String?,
      registrationYear: json['registrationYear']?.toString(),
      accountHolder: json['accountHolder'] as String?,
      accountNumber: json['accountNumber'] as String?,
      ifsc: json['ifsc'] as String?,
      panCardNumber: json['panCardNumber'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] != null
          ? DateTime.tryParse(json['dob'].toString())
          : null,
      about: json['about'] as String?,
      incompleteItems: (json['incompleteItems'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      address: json['address'],
      clinics: (json['clinics'] as List<dynamic>?)
          ?.map((e) => Clinics.fromJson(e))
          .toList(),
      availableTimeSlot: (json['availableTimeSlot'] as List<dynamic>?)
          ?.whereType<Map<String, dynamic>>()
          .map(AvailableTimeSlot.fromJson)
          .toList(),
    );
  }

  PhysioProfile copyWith({
    int? drId,
    String? profilePic,
    String? fullName,
    String? firstName,
    String? middleName,
    String? lastName,
    String? email,
    int? experience,
    String? specialisation,
    String? qualification,
    String? college,
    int? rating,
    String? languagesSpoken,
    double? doctorFees,
    double? onlineFees,
    double? offlineFees,
    String? registrationNumber,
    String? registrationCouncil,
    String? registrationYear,
    String? accountHolder,
    String? accountNumber,
    String? ifsc,
    String? panCardNumber,
    String? gender,
    DateTime? dob,
    String? about,
    List<String>? incompleteItems,
    List<dynamic>? address,
    List<Clinics>? clinics,
    List<AvailableTimeSlot>? availableTimeSlot,
  }) {
    return PhysioProfile(
      drId: drId ?? this.drId,
      profilePic: profilePic ?? this.profilePic,
      fullName: fullName ?? this.fullName,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      experience: experience ?? this.experience,
      specialisation: specialisation ?? this.specialisation,
      qualification: qualification ?? this.qualification,
      college: college ?? this.college,
      rating: rating,
      languagesSpoken: languagesSpoken ?? this.languagesSpoken,
      doctorFees: doctorFees ?? this.doctorFees,
      onlineFees: onlineFees ?? this.onlineFees,
      offlineFees: offlineFees ?? this.offlineFees,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      registrationCouncil: registrationCouncil ?? this.registrationCouncil,
      registrationYear: registrationYear ?? this.registrationYear,
      // These were previously dropped by copyWith — so attaching clinics
      // (data.copyWith(clinics: ...)) silently nulled the bank/gender/dob and
      // the profile looked "bank not set" even when it was saved.
      accountHolder: accountHolder ?? this.accountHolder,
      accountNumber: accountNumber ?? this.accountNumber,
      ifsc: ifsc ?? this.ifsc,
      panCardNumber: panCardNumber ?? this.panCardNumber,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      about: about ?? this.about,
      incompleteItems: incompleteItems ?? this.incompleteItems,
      address: address ?? this.address,
      clinics: clinics ?? this.clinics,
      availableTimeSlot: availableTimeSlot ?? this.availableTimeSlot,
    );
  }

  @override
  List<Object?> get props => [
    fullName,
    email,
    experience,
    specialisation,
    clinics,
  ];
}

class Experience {
  String? organizationName;
  String? position;
  DateTime? from;
  DateTime? to;
  String? location;
}

class Clinics extends Equatable {
  final String? name;
  final DateTime? from;
  final DateTime? to;
  final String? location;

  const Clinics({this.name, this.from, this.to, this.location});

  factory Clinics.fromJson(Map<String, dynamic> json) {
    return Clinics(
      name: json['name'],
      from: json['from'] != null ? DateTime.parse(json['from']) : null,
      to: json['to'] != null ? DateTime.parse(json['to']) : null,
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'from': from?.toIso8601String(),
      'to': to?.toIso8601String(),
      'location': location,
    };
  }

  @override
  List<Object?> get props => [name, from, to, location];
}

class Education {
  String? name;
  String? specialization;
  String? field;
  DateTime? from;
  DateTime? to;
}

class Certificates {
  String? name;
  DateTime? expiry;
}

class AvailableTimeSlot {
  String? dayOfWeek;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  int? breakDuration;
  int? sessionDuration;
  int? addressId;

  AvailableTimeSlot({
    this.dayOfWeek,
    this.startTime,
    this.endTime,
    this.breakDuration,
    this.sessionDuration,
    this.addressId,
  });

  factory AvailableTimeSlot.fromJson(Map<String, dynamic> json) {
    List<String> startTimeParts = json["startTime"].split(":");
    List<String> endTimeParts = json["endTime"].split(":");

    return AvailableTimeSlot(
      dayOfWeek: json["dayOfWeek"],
      startTime: TimeOfDay(
        hour: int.parse(startTimeParts[0]),
        minute: int.parse(startTimeParts[1]),
      ),
      endTime: TimeOfDay(
        hour: int.parse(endTimeParts[0]),
        minute: int.parse(endTimeParts[1]),
      ),
      breakDuration: json["breakDuration"],
      sessionDuration: json["sessionDuration"],
      addressId: json["addressId"],
    );
  }
}
