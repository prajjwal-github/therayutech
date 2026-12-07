// Models for TimeSlot API Integration

class TimeSlot {
  final int? timeSlotId;
  final String mode; // online, offline, holiday
  final List<String> dayOfWeek; // mon, tue, wed, thu, fri, sat, sun
  final String? onlineStartTime;
  final String? onlineEndTime;
  final int? onlineBreakDuration;
  final int? onlineSessionDuration;
  final String? offlineStartTime;
  final String? offlineEndTime;
  final int? offlineBreakDuration;
  final int? offlineSessionDuration;
  final int? doctorId;
  final int? offlineAddressId;

  TimeSlot({
    this.timeSlotId,
    required this.mode,
    required this.dayOfWeek,
    this.onlineStartTime,
    this.onlineEndTime,
    this.onlineBreakDuration,
    this.onlineSessionDuration,
    this.offlineStartTime,
    this.offlineEndTime,
    this.offlineBreakDuration,
    this.offlineSessionDuration,
    this.doctorId,
    this.offlineAddressId,
  });

  Map<String, dynamic> toJson() {
    return {
      if (timeSlotId != null) 'timeSlotId': timeSlotId,
      'mode': mode,
      'dayOfWeek': dayOfWeek,
      if (onlineStartTime != null) 'onlineStartTime': onlineStartTime,
      if (onlineEndTime != null) 'onlineEndTime': onlineEndTime,
      if (onlineBreakDuration != null)
        'onlineBreakDuration': onlineBreakDuration,
      if (onlineSessionDuration != null)
        'onlineSessionDuration': onlineSessionDuration,
      if (offlineStartTime != null) 'offlineStartTime': offlineStartTime,
      if (offlineEndTime != null) 'offlineEndTime': offlineEndTime,
      if (offlineBreakDuration != null)
        'offlineBreakDuration': offlineBreakDuration,
      if (offlineSessionDuration != null)
        'offlineSessionDuration': offlineSessionDuration,
      if (doctorId != null) 'doctorId': doctorId,
      if (offlineAddressId != null) 'offlineAddressId': offlineAddressId,
    };
  }

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      timeSlotId: json['timeSlotId'],
      mode: json['mode'],
      dayOfWeek: json['dayOfWeek'] is List
          ? List<String>.from(json['dayOfWeek'] as List)
          : [json['dayOfWeek'].toString()],
      onlineStartTime: json['onlineStartTime'],
      onlineEndTime: json['onlineEndTime'],
      onlineBreakDuration: json['onlineBreakDuration'],
      onlineSessionDuration: json['onlineSessionDuration'],
      offlineStartTime: json['offlineStartTime'],
      offlineEndTime: json['offlineEndTime'],
      offlineBreakDuration: json['offlineBreakDuration'],
      offlineSessionDuration: json['offlineSessionDuration'],
      doctorId: json['doctorId'],
      offlineAddressId: json['offlineAddressId'],
    );
  }
}

class GetTimeSlotResponse {
  final int timeSlotId;
  final String mode;
  final String dayOfWeek;
  final String? onlineStartTime;
  final String? onlineEndTime;
  final int? onlineBreakDuration;
  final int? onlineSessionDuration;
  final String? offlineStartTime;
  final String? offlineEndTime;
  final int? offlineBreakDuration;
  final int? offlineSessionDuration;
  final String? offlineAddress;
  final String doctorName;

  GetTimeSlotResponse({
    required this.timeSlotId,
    required this.mode,
    required this.dayOfWeek,
    this.onlineStartTime,
    this.onlineEndTime,
    this.onlineBreakDuration,
    this.onlineSessionDuration,
    this.offlineStartTime,
    this.offlineEndTime,
    this.offlineBreakDuration,
    this.offlineSessionDuration,
    this.offlineAddress,
    required this.doctorName,
  });

  factory GetTimeSlotResponse.fromJson(Map<String, dynamic> json) {
    return GetTimeSlotResponse(
      timeSlotId: json['timeSlotId'],
      mode: json['mode'] ?? '',
      dayOfWeek: json['dayOfWeek'] ?? '',
      onlineStartTime: json['onlineStartTime'],
      onlineEndTime: json['onlineEndTime'],
      onlineBreakDuration: json['onlineBreakDuration'],
      onlineSessionDuration: json['onlineSessionDuration'],
      offlineStartTime: json['offlineStartTime'],
      offlineEndTime: json['offlineEndTime'],
      offlineBreakDuration: json['offlineBreakDuration'],
      offlineSessionDuration: json['offlineSessionDuration'],
      offlineAddress: json['offlineAddress'],
      doctorName: json['doctorName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timeSlotId': timeSlotId,
      'mode': mode,
      'dayOfWeek': dayOfWeek,
      if (onlineStartTime != null) 'onlineStartTime': onlineStartTime,
      if (onlineEndTime != null) 'onlineEndTime': onlineEndTime,
      if (onlineBreakDuration != null)
        'onlineBreakDuration': onlineBreakDuration,
      if (onlineSessionDuration != null)
        'onlineSessionDuration': onlineSessionDuration,
      if (offlineStartTime != null) 'offlineStartTime': offlineStartTime,
      if (offlineEndTime != null) 'offlineEndTime': offlineEndTime,
      if (offlineBreakDuration != null)
        'offlineBreakDuration': offlineBreakDuration,
      if (offlineSessionDuration != null)
        'offlineSessionDuration': offlineSessionDuration,
      if (offlineAddress != null) 'offlineAddress': offlineAddress,
      'doctorName': doctorName,
    };
  }
}

// helper class for clinic address
class ClinicAddress {
  final int id;
  final String name;
  final String fullAddress;

  ClinicAddress({
    required this.id,
    required this.name,
    required this.fullAddress,
  });

  factory ClinicAddress.fromJson(Map<String, dynamic> json) {
    return ClinicAddress(
      id: json['id'],
      name: json['clinicName'] ?? '',
      fullAddress: json['fullAddress'] ?? '',
    );
  }
}
