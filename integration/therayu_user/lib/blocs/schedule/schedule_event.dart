import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/schedule_model.dart';

abstract class ScheduleEvent extends Equatable {
  const ScheduleEvent();

  @override
  List<Object?> get props => [];
}

class LoadSchedule extends ScheduleEvent {}

/// Silent refresh — re-fetches the schedule WITHOUT flashing the loading
/// spinner and preserves the currently-selected category filter. Used for
/// auto-updating appointment statuses (timer tick / app resume) so a status
/// changed by the doctor (confirmed / completed / cancelled) shows up on its
/// own, without the user pulling to refresh.
class RefreshSchedule extends ScheduleEvent {}

class FilterScheduleByCategory extends ScheduleEvent {
  final AppointmentCategory? category;

  const FilterScheduleByCategory({required this.category});

  @override
  List<Object?> get props => [category];
}

class CancelSchedule extends ScheduleEvent {
  final int appointmentId;
  final String? reason;

  const CancelSchedule({required this.appointmentId, this.reason});

  @override
  List<Object?> get props => [appointmentId, reason];
}

class RescheduleSchedule extends ScheduleEvent {
  final int appointmentId;

  const RescheduleSchedule({required this.appointmentId});

  @override
  List<Object?> get props => [appointmentId];
}
