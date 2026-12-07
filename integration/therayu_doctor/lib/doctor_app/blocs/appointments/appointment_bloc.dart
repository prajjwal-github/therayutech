import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/appointments/appointment_states.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/demo_data.dart';

class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  final DoctorServices doctorServices;
  AppointmentBloc({DoctorServices? doctorServices})
    : doctorServices = doctorServices ?? DoctorServices(),
      super(AppointmentInitial()) {
    on<LoadAppointments>(_onLoadAppointments);
    on<RefreshAppointments>(_onRefreshAppointments);
    on<FilterAppointments>(_onFilterAppointments);
    on<SearchAppointments>(_onSearchAppointments);
    on<ChangeDateFilter>(_onChangeDateFilter);
    on<ChangeStatusFilter>(_onChangeStatusFilter);
    on<UpdateAppointmentStatus>(_onUpdateAppointmentStatus);
  }

  Future<void> _onLoadAppointments(
    LoadAppointments event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(AppointmentLoading());

    try {
      final allAppointments = useDemoData
          ? demoAppointmentsForDate(event.selectedDate)
          : await doctorServices.fetchAllAppointments();
      final filteredAppointments = _filterAppointmentsList(
        allAppointments,
        event.selectedDate,
        AppointmentStatus.upcoming,
        '',
      );

      emit(
        AppointmentLoaded(
          allAppointments: allAppointments,
          filteredAppointments: filteredAppointments,
          selectedDate: event.selectedDate,
          currentStatus: AppointmentStatus.upcoming,
          searchQuery: '',
        ),
      );
    } catch (e) {
      emit(AppointmentError(message: 'Failed to load appointments: $e'));
    }
  }

  /// Silent re-fetch: keeps date/status/search, no loading spinner. A failure
  /// is swallowed so an auto-refresh tick never blanks the list in view.
  Future<void> _onRefreshAppointments(
    RefreshAppointments event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state is! AppointmentLoaded) return;
    final currentState = state as AppointmentLoaded;
    try {
      final allAppointments = useDemoData
          ? demoAppointmentsForDate(currentState.selectedDate)
          : await doctorServices
              .fetchAllAppointments();
      final filtered = _filterAppointmentsList(
        allAppointments,
        currentState.selectedDate,
        currentState.currentStatus,
        currentState.searchQuery,
      );
      emit(currentState.copyWith(
        allAppointments: allAppointments,
        filteredAppointments: filtered,
      ));
    } catch (_) {
      // Keep the current list on a transient failure.
    }
  }

  Future<void> _onFilterAppointments(
    FilterAppointments event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state is AppointmentLoaded) {
      final currentState = state as AppointmentLoaded;

      final filteredAppointments = _filterAppointmentsList(
        currentState.allAppointments,
        event.selectedDate,
        event.status,
        event.searchQuery,
      );

      emit(
        currentState.copyWith(
          filteredAppointments: filteredAppointments,
          selectedDate: event.selectedDate,
          currentStatus: event.status,
          searchQuery: event.searchQuery,
        ),
      );
    }
  }

  Future<void> _onSearchAppointments(
    SearchAppointments event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state is AppointmentLoaded) {
      final currentState = state as AppointmentLoaded;

      final filteredAppointments = _filterAppointmentsList(
        currentState.allAppointments,
        currentState.selectedDate,
        currentState.currentStatus,
        event.query,
      );

      emit(
        currentState.copyWith(
          filteredAppointments: filteredAppointments,
          searchQuery: event.query,
        ),
      );
    }
  }

  Future<void> _onChangeDateFilter(
    ChangeDateFilter event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state is AppointmentLoaded) {
      final currentState = state as AppointmentLoaded;
      emit(AppointmentLoading());

      try {
        final allAppointments = useDemoData
            ? demoAppointmentsForDate(event.selectedDate)
            : await doctorServices.fetchAllAppointments();
        final filteredAppointments = _filterAppointmentsList(
          allAppointments,
          event.selectedDate,
          currentState.currentStatus,
          currentState.searchQuery,
        );

        emit(
          currentState.copyWith(
            allAppointments: allAppointments,
            filteredAppointments: filteredAppointments,
            selectedDate: event.selectedDate,
          ),
        );
      } catch (e) {
        emit(AppointmentError(message: 'Failed to load appointments: $e'));
      }
    }
  }

  Future<void> _onChangeStatusFilter(
    ChangeStatusFilter event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state is AppointmentLoaded) {
      final currentState = state as AppointmentLoaded;

      final filteredAppointments = _filterAppointmentsList(
        currentState.allAppointments,
        currentState.selectedDate,
        event.status,
        currentState.searchQuery,
      );

      emit(
        currentState.copyWith(
          filteredAppointments: filteredAppointments,
          currentStatus: event.status,
        ),
      );
    }
  }

  Future<void> _onUpdateAppointmentStatus(
    UpdateAppointmentStatus event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state is! AppointmentLoaded) return;
    final currentState = state as AppointmentLoaded;
    try {
      await doctorServices.updateAppointmentStatus(event.appointmentId, event.status);
      // Reload appointments for the same date after status change
      final allAppointments = useDemoData
          ? demoAppointmentsForDate(event.selectedDate)
          : await doctorServices.fetchAllAppointments();
      final filtered = _filterAppointmentsList(
        allAppointments,
        event.selectedDate,
        currentState.currentStatus,
        currentState.searchQuery,
      );
      emit(currentState.copyWith(allAppointments: allAppointments, filteredAppointments: filtered));
    } catch (e) {
      emit(AppointmentError(message: 'Status update failed: $e'));
      emit(currentState);
    }
  }

  List<Appointment> _filterAppointmentsList(
    List<Appointment> appointments,
    DateTime selectedDate,
    AppointmentStatus status,
    String searchQuery,
  ) {
    return appointments.where((appointment) {
      // Completed/Missed are history — show them all regardless of the picked
      // date, so a finished appointment keeps showing in its tab (not just on
      // the day it happened). The date filter only scopes the Upcoming tab.
      final bool isHistory = status == AppointmentStatus.completed ||
          status == AppointmentStatus.missed;
      final bool matchesDate = isHistory ||
          AppointmentHelper.isSameDate(
            appointment.appointmentDateTime,
            selectedDate,
          );
      final bool matchesStatus = appointment.status == status;
      final bool matchesSearch =
          searchQuery.isEmpty ||
          appointment.patientName.toLowerCase().contains(
            searchQuery.toLowerCase(),
          ) ||
          appointment.complaint.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );

      return matchesDate && matchesStatus && matchesSearch;
    }).toList();
  }
}
