import 'package:equatable/equatable.dart';

abstract class DoctorDashboardState extends Equatable {
  const DoctorDashboardState();

  @override
  List<Object> get props => [];
}

class DoctorDashboardInitial extends DoctorDashboardState {}

class DoctorDashboardLoading extends DoctorDashboardState {}

class DoctorDashboardLoaded extends DoctorDashboardState {
  //upper part
  final String doctorName;
  final String? profilePicUrl;
  final int patientCount;
  final int todayPatientIncrease;
  final int todayAppointments;
  final DateTime? nextAppointmentTime;
  //lower part
  final List<dynamic> upcomingAppointments;
  // Profile completeness (drives the "complete your profile" banner).
  final bool profileComplete;
  final List<String> incompleteItems;

  const DoctorDashboardLoaded({
    required this.doctorName,
    this.profilePicUrl,
    required this.patientCount,
    required this.todayPatientIncrease,
    required this.todayAppointments,
    required this.nextAppointmentTime,
    required this.upcomingAppointments,
    this.profileComplete = true,
    this.incompleteItems = const [],
  });

  @override
  List<Object> get props => [
    doctorName,
    profilePicUrl ?? "",
    patientCount,
    todayPatientIncrease,
    todayAppointments,
    nextAppointmentTime ?? "",
    upcomingAppointments,
    profileComplete,
    incompleteItems,
  ];
}

class DoctorDashboardError extends DoctorDashboardState {
  final String message;

  const DoctorDashboardError({required this.message});

  @override
  List<Object> get props => [message];
}

class DoctorDashboardUnauthorized extends DoctorDashboardState {
  const DoctorDashboardUnauthorized();
}
