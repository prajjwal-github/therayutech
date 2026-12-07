import 'package:equatable/equatable.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';

abstract class AppointmentState extends Equatable {
  const AppointmentState();

  @override
  List<Object> get props => [];
}

class AppointmentInitial extends AppointmentState {}

class AppointmentLoading extends AppointmentState {}

class AppointmentLoaded extends AppointmentState {
  final List<Appointment> allAppointments;
  final List<Appointment> filteredAppointments;
  final DateTime selectedDate;
  final AppointmentStatus currentStatus;
  final String searchQuery;

  const AppointmentLoaded({
    required this.allAppointments,
    required this.filteredAppointments,
    required this.selectedDate,
    required this.currentStatus,
    required this.searchQuery,
  });

  @override
  List<Object> get props => [
    allAppointments,
    filteredAppointments,
    selectedDate,
    currentStatus,
    searchQuery,
  ];

  AppointmentLoaded copyWith({
    List<Appointment>? allAppointments,
    List<Appointment>? filteredAppointments,
    DateTime? selectedDate,
    AppointmentStatus? currentStatus,
    String? searchQuery,
  }) {
    return AppointmentLoaded(
      allAppointments: allAppointments ?? this.allAppointments,
      filteredAppointments: filteredAppointments ?? this.filteredAppointments,
      selectedDate: selectedDate ?? this.selectedDate,
      currentStatus: currentStatus ?? this.currentStatus,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class AppointmentError extends AppointmentState {
  final String message;

  const AppointmentError({required this.message});

  @override
  List<Object> get props => [message];
}
