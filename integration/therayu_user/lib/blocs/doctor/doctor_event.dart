import 'package:equatable/equatable.dart';

abstract class DoctorEvent extends Equatable {
  const DoctorEvent();
  @override
  List<Object?> get props => [];
}

class LoadDoctorDetails extends DoctorEvent {
  final int doctorId;
  const LoadDoctorDetails({required this.doctorId});

  @override
  List<Object?> get props => [doctorId];
}

/// Fired when the Availability tab is opened or the selected date changes.
/// Loads the weekly availability schedule AND the booked slots for [selectedDate].
class LoadDoctorAvailability extends DoctorEvent {
  final int doctorId;
  final DateTime selectedDate;

  const LoadDoctorAvailability({
    required this.doctorId,
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [doctorId, selectedDate];
}
