import 'package:therayu_doctor/doctor_app/models/time_slot.dart';

/// Base state class for online scheduling
abstract class ScheduleOnlineState {
  const ScheduleOnlineState();
}

/// Initial state
class ScheduleOnlineInitial extends ScheduleOnlineState {
  const ScheduleOnlineInitial();
}

/// Loading state when fetching data
class FetchOnlineLoading extends ScheduleOnlineState {
  const FetchOnlineLoading();
}

/// Loading state when uploading data
class UploadOnlineLoading extends ScheduleOnlineState {
  const UploadOnlineLoading();
}

/// Success state when schedule is loaded
class ScheduleOnlineLoaded extends ScheduleOnlineState {
  final TimeSlot timeslotData;

  const ScheduleOnlineLoaded({required this.timeslotData});
}

/// Success state when upload is complete.
///
/// [partial] is true when the online schedule saved but the mirrored in-person
/// (offline) copy did not — so the UI can flag it as a warning rather than a
/// clean success.
class ScheduleOnlineUploadSuccess extends ScheduleOnlineState {
  final String message;
  final bool partial;

  const ScheduleOnlineUploadSuccess({
    required this.message,
    this.partial = false,
  });
}

/// Error state
class ScheduleOnlineError extends ScheduleOnlineState {
  final String message;

  const ScheduleOnlineError({required this.message});
}

/// State when all time slots are loaded
class AllTimeSlotsLoaded extends ScheduleOnlineState {
  final List<TimeSlot> timeSlots;

  const AllTimeSlotsLoaded({required this.timeSlots});
}
