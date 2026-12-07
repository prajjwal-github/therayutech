import 'package:flutter/material.dart';

/// Base event class for online scheduling
abstract class ScheduleOnlineEvent {
  const ScheduleOnlineEvent();
}

/// Event to fetch existing online schedule
class FetchScheduleOnline extends ScheduleOnlineEvent {
  final int availabilityId;

  const FetchScheduleOnline({required this.availabilityId});
}

/// Event to upload/update online schedule
class UploadScheduleOnline extends ScheduleOnlineEvent {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final List<String> days;
  final int slotDuration;
  final int breakDuration;
  final double? fees;

  /// When true, also save the SAME hours as an in-person (offline) schedule at
  /// [offlineAddressId] (the doctor's registered clinic) — CR #5.
  final bool alsoOffline;
  final int? offlineAddressId;

  const UploadScheduleOnline({
    required this.startTime,
    required this.endTime,
    required this.days,
    required this.slotDuration,
    required this.breakDuration,
    this.fees,
    this.alsoOffline = false,
    this.offlineAddressId,
  });
}

/// Event to fetch all online time slots
class FetchAllOnlineTimeSlots extends ScheduleOnlineEvent {
  const FetchAllOnlineTimeSlots();
}