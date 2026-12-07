import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';

abstract class AppointmentEvent extends Equatable {
  const AppointmentEvent();

  @override
  List<Object> get props => [];
}

class LoadAppointments extends AppointmentEvent {
  final DateTime selectedDate;

  const LoadAppointments({required this.selectedDate});

  @override
  List<Object> get props => [selectedDate];
}

/// Silent re-fetch for the currently-selected date — no loading spinner, keeps
/// the active status filter, search query and date. Drives auto-updating of
/// appointment statuses (timer tick / app resume) so a change made by the
/// patient (cancel / reschedule) appears without a manual reload.
class RefreshAppointments extends AppointmentEvent {}

class FilterAppointments extends AppointmentEvent {
  final DateTime selectedDate;
  final AppointmentStatus status;
  final String searchQuery;

  const FilterAppointments({
    required this.selectedDate,
    required this.status,
    required this.searchQuery,
  });

  @override
  List<Object> get props => [selectedDate, status, searchQuery];
}

class SearchAppointments extends AppointmentEvent {
  final String query;

  const SearchAppointments({required this.query});

  @override
  List<Object> get props => [query];
}

class ChangeDateFilter extends AppointmentEvent {
  final DateTime selectedDate;

  const ChangeDateFilter({required this.selectedDate});

  @override
  List<Object> get props => [selectedDate];
}

class ChangeStatusFilter extends AppointmentEvent {
  final AppointmentStatus status;

  const ChangeStatusFilter({required this.status});

  @override
  List<Object> get props => [status];
}

class UpdateAppointmentStatus extends AppointmentEvent {
  final int appointmentId;
  final String status;
  final DateTime selectedDate;

  const UpdateAppointmentStatus({
    required this.appointmentId,
    required this.status,
    required this.selectedDate,
  });

  @override
  List<Object> get props => [appointmentId, status, selectedDate];
}
