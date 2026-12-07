import 'package:therayu_doctor/doctor_app/models/time_slot.dart';

/// Base state class for offline scheduling
abstract class ScheduleOfflineState {
  const ScheduleOfflineState();
}

/// Initial state
class ScheduleOfflineInitial extends ScheduleOfflineState {
  const ScheduleOfflineInitial();
}

/// Loading state when fetching clinics
class ClinicsLoading extends ScheduleOfflineState {
  const ClinicsLoading();
}

/// Success state when clinics are loaded
class ClinicsLoaded extends ScheduleOfflineState {
  final List<ClinicAddress> clinics;

  const ClinicsLoaded({required this.clinics});
}

/// Loading state when fetching schedule
class FetchOfflineLoading extends ScheduleOfflineState {
  const FetchOfflineLoading();
}

/// Loading state when uploading schedule
class UploadOfflineLoading extends ScheduleOfflineState {
  const UploadOfflineLoading();
}

/// Success state when schedule is loaded
class ScheduleOfflineLoaded extends ScheduleOfflineState {
  final TimeSlot timeslotData;
  final List<ClinicAddress>? clinics; // Maintain clinics in state

  const ScheduleOfflineLoaded({required this.timeslotData, this.clinics});
}

/// Success state when upload is complete
class ScheduleOfflineUploadSuccess extends ScheduleOfflineState {
  final String message;
  final List<ClinicAddress>? clinics; // Maintain clinics in state

  const ScheduleOfflineUploadSuccess({required this.message, this.clinics});
}

/// Error state
class ScheduleOfflineError extends ScheduleOfflineState {
  final String message;
  final List<ClinicAddress>? clinics; // Maintain clinics in state

  const ScheduleOfflineError({required this.message, this.clinics});
}
