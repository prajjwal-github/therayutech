import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/time_slot.dart';

/// Base event class for offline scheduling
abstract class ScheduleOfflineEvent {
  const ScheduleOfflineEvent();
}

/// Event to fetch clinic addresses
class FetchClinicAddresses extends ScheduleOfflineEvent {
  final List<ClinicAddress>? preloadedClinics;

  const FetchClinicAddresses({this.preloadedClinics});
}

/// Event to fetch existing offline schedule
class FetchScheduleOffline extends ScheduleOfflineEvent {
  final int availabilityId;

  const FetchScheduleOffline({required this.availabilityId});
}

/// Event to upload/update offline schedule
class UploadScheduleOffline extends ScheduleOfflineEvent {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final List<String> days;
  final int slotDuration;
  final int breakDuration;
  final double fees;
  final int addressId;

  const UploadScheduleOffline({
    required this.startTime,
    required this.endTime,
    required this.days,
    required this.slotDuration,
    required this.breakDuration,
    required this.fees,
    required this.addressId,
  });
}
