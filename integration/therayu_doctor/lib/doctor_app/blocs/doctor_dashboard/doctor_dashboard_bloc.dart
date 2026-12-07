import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_dashboard/doctor_dashboard_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_dashboard/doctor_dashboard_states.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/services/local_notification_service.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'package:therayu_doctor/utils/exceptions.dart';
import 'package:http/http.dart' as http;

class DoctorDashboardBloc
    extends Bloc<DoctorDashboardEvent, DoctorDashboardState> {
  final DoctorServices _services = DoctorServices();
  DoctorDashboardBloc() : super(DoctorDashboardInitial()) {
    on<LoadDoctorDashboard>(_onLoadDoctorDashboard);
  }

  Future<void> _onLoadDoctorDashboard(
    LoadDoctorDashboard event,
    Emitter<DoctorDashboardState> emit,
  ) async {
    debugPrint("Doctor Dashboard Load Appointment event called");
    emit(DoctorDashboardLoading());

    if (useDemoData) {
      final http.Response response = demoDashboardResponse();
      final Map<String, dynamic> dashboardData = jsonDecode(response.body);
      final List<Appointment> appointments = demoAppointmentsForDate(DateTime.now());
      emit(DoctorDashboardLoaded(
        doctorName: dashboardData["doctorName"],
        profilePicUrl: dashboardData["profilePicUrl"] as String?,
        patientCount: dashboardData["dailyPatientCount"],
        todayPatientIncrease: dashboardData["dailyPatientIncrease"],
        todayAppointments: dashboardData["dailyAppointmentCount"],
        upcomingAppointments: appointments,
        nextAppointmentTime: dashboardData["nextAppointmentTime"] != null
            ? DateTime.tryParse(dashboardData["nextAppointmentTime"])
            : null,
      ));
      return;
    }

    try {
      final http.Response response = await _services.doctorDashboard();
      debugPrint(
        "Response of dashboard api ${response.statusCode} ${response.body}",
      );
      Map<String, dynamic> dashboardData = jsonDecode(response.body);
      final List<Appointment> todaysAppointments = await _services
          .fetchAppointmentsForDate(DateTime.now());
      // Upcoming across all days (online + offline), not just today (CR #31).
      final List<Appointment> upcoming = await _services.fetchAllAppointments();

      // Schedule on-device 15- & 5-minute reminders for today's appointments.
      _scheduleReminders(todaysAppointments);

      emit(
        DoctorDashboardLoaded(
          doctorName: dashboardData["doctorName"],
          profilePicUrl: dashboardData["profilePicUrl"] as String?,
          patientCount: dashboardData["dailyPatientCount"],
          todayPatientIncrease: dashboardData["dailyPatientIncrease"],
          todayAppointments: dashboardData["dailyAppointmentCount"],
          upcomingAppointments: upcoming,
          nextAppointmentTime: dashboardData["nextAppointmentTime"] != null
              ? DateTime.tryParse(dashboardData["nextAppointmentTime"])
              : null,
          // Default to "complete" if the field is absent (older backend) so we
          // never nag a doctor the server considers fully set up.
          profileComplete: dashboardData["profileComplete"] as bool? ?? true,
          incompleteItems: (dashboardData["incompleteItems"] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
        ),
      );
    } catch (e) {
      if (e is UnauthorizedException) {
        emit(const DoctorDashboardUnauthorized());
      } else {
        emit(DoctorDashboardError(message: 'Failed to load dashboard: $e'));
      }
    }
  }

  /// Schedule on-device reminders (15 & 5 min before) for future appointments.
  void _scheduleReminders(List<Appointment> appointments) {
    final now = DateTime.now();
    final reminders = appointments
        .where((a) => a.appointmentDateTime.isAfter(now))
        .map((a) => AppointmentReminder(
              appointmentId: a.id,
              appointmentTime: a.appointmentDateTime,
              label: 'Appointment with ${a.patientName}',
            ))
        .toList();
    LocalNotificationService.instance.scheduleAppointmentReminders(reminders);
  }
}
