import 'package:equatable/equatable.dart';
import 'package:therayu_user/models/schedule_model.dart';

abstract class ScheduleState extends Equatable {
  const ScheduleState();
  @override
  List<Object?> get props => [];
}

class ScheduleInitial extends ScheduleState {}

class ScheduleLoading extends ScheduleState {}

class ScheduleLoaded extends ScheduleState {
  final List<ScheduleModel> allSchedules;
  final List<ScheduleModel> filteredSchedules;
  final AppointmentCategory? currentCategory;

  const ScheduleLoaded({
    required this.allSchedules,
    required this.filteredSchedules,
    required this.currentCategory,
  });

  ScheduleLoaded copyWith({
    List<ScheduleModel>? allSchedules,
    List<ScheduleModel>? filteredSchedules,
    AppointmentCategory? currentCategory,
  }) {
    return ScheduleLoaded(
      allSchedules: allSchedules ?? this.allSchedules,
      filteredSchedules: filteredSchedules ?? this.filteredSchedules,
      currentCategory: currentCategory ?? this.currentCategory,
    );
  }

  @override
  List<Object?> get props => [allSchedules, filteredSchedules, currentCategory];
}

class ScheduleError extends ScheduleState {
  final String message;

  const ScheduleError(this.message);

  @override
  List<Object?> get props => [message];
}
