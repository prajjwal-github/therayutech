import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/schedule/schedule_event.dart';
import 'package:therayu_user/blocs/schedule/schedule_state.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/notification_service.dart';
import 'package:therayu_user/utils/enums.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {

  final AppointmentService _appointmentService = AppointmentService();

  ScheduleBloc() : super(ScheduleInitial()) {
    on<LoadSchedule>(_onLoadSchedule);
    on<RefreshSchedule>(_onRefreshSchedule);
    on<FilterScheduleByCategory>(_onFilterScheduleByCategory);
    on<CancelSchedule>(_onCancelSchedule);
    on<RescheduleSchedule>(_onRescheduleSchedule);
  }

  /// Silent re-fetch: no loading spinner, keeps the current category filter.
  /// A network error is swallowed so an auto-refresh tick never wipes the list
  /// the user is looking at. Falls back to a normal load if nothing's loaded.
  Future<void> _onRefreshSchedule(
    RefreshSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state is! ScheduleLoaded) {
      await _onLoadSchedule(LoadSchedule(), emit);
      return;
    }
    final current = state as ScheduleLoaded;
    try {
      final List<Map<String, dynamic>> raw =
          await _appointmentService.getSchedule();
      final List<ScheduleModel> schedules =
          raw.map((e) => ScheduleModel.fromJson(e)).toList();
      _scheduleReminders(schedules);
      final filtered = current.currentCategory == null
          ? schedules
          : schedules
              .where((s) => s.category == current.currentCategory)
              .toList();
      emit(current.copyWith(
        allSchedules: schedules,
        filteredSchedules: filtered,
      ));
    } catch (_) {
      // Keep showing the existing list on a transient failure.
    }
  }

  Future<void> _onLoadSchedule(
    LoadSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    emit(ScheduleLoading());
    try {
      final List<Map<String, dynamic>> raw = await _appointmentService
          .getSchedule();
      final List<ScheduleModel> schedules = raw
          .map((e) => ScheduleModel.fromJson(e))
          .toList();

      // Schedule 15-min reminders for upcoming confirmed appointments
      _scheduleReminders(schedules);

      emit(
        ScheduleLoaded(
          allSchedules: schedules,
          filteredSchedules: schedules,
          currentCategory: null,
        ),
      );
    } catch (e) {
      emit(ScheduleError(e.toString()));
    }
  }

  void _scheduleReminders(List<ScheduleModel> schedules) {
    final now = DateTime.now();
    for (final s in schedules) {
      final id = s.appointmentId ?? s.id.hashCode;

      // Follow-up recall: 7 days after a completed session, nudge to rebook.
      if (s.status == AppointmentStatus.completed) {
        NotificationService.scheduleFollowUpRecall(
          id: 300000 + id.abs() % 90000,
          providerName: s.providerName,
          appointmentTime: s.scheduledAt,
          days: 7,
        );
        continue;
      }

      if (s.status != AppointmentStatus.confirmed) continue;
      if (!s.scheduledAt.isAfter(now.add(const Duration(minutes: 5)))) continue;
      final base = 2000 + id.abs() % 10000;
      // 15-minute reminder
      NotificationService.scheduleAppointmentReminder(
        id: base,
        providerName: s.providerName,
        appointmentTime: s.scheduledAt,
        minutesBefore: 15,
      );
      // 5-minute reminder (different id so it doesn't overwrite the 15-min one)
      NotificationService.scheduleAppointmentReminder(
        id: base + 100000,
        providerName: s.providerName,
        appointmentTime: s.scheduledAt,
        minutesBefore: 5,
      );
    }
  }

  void _onFilterScheduleByCategory(
    FilterScheduleByCategory event,
    Emitter<ScheduleState> emit,
  ) {
    if (state is ScheduleLoaded) {
      final currentState = state as ScheduleLoaded;

      final List<ScheduleModel> filtered = event.category == null
          ? currentState.allSchedules
          : currentState.allSchedules
                .where((s) => s.category == event.category)
                .toList();

      emit(
        currentState.copyWith(
          filteredSchedules: filtered,
          currentCategory: event.category,
        ),
      );
    }
  }

  Future<void> _onCancelSchedule(
    CancelSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state is ScheduleLoaded) {
      final currentState = state as ScheduleLoaded;
      try {
        await _appointmentService.cancelAppointment(event.appointmentId,
            reason: event.reason);
        final updated = currentState.allSchedules.map((s) {
          if (s.appointmentId == event.appointmentId) {
            return ScheduleModel(
              id: s.id,
              appointmentId: s.appointmentId,
              title: s.title,
              providerName: s.providerName,
              category: s.category,
              status: AppointmentStatus.cancelled,
              scheduledAt: s.scheduledAt,
              mode: s.mode,
              meetingId: s.meetingId,
            );
          }
          return s;
        }).toList();

        final filtered = currentState.currentCategory == null
            ? updated
            : updated
                  .where((s) => s.category == currentState.currentCategory)
                  .toList();

        emit(
          currentState.copyWith(
            allSchedules: updated,
            filteredSchedules: filtered,
          ),
        );
      } catch (e) {
        emit(ScheduleError("Couldn't cancel appointment. Please try again."));
        emit(currentState);
      }
    }
  }

  Future<void> _onRescheduleSchedule(
    RescheduleSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state is ScheduleLoaded) {
      final currentState = state as ScheduleLoaded;
      try {
        await _appointmentService.rescheduleAppointment(event.appointmentId);
        final updated = currentState.allSchedules.map((s) {
          if (s.appointmentId == event.appointmentId) {
            return ScheduleModel(
              id: s.id,
              appointmentId: s.appointmentId,
              title: s.title,
              providerName: s.providerName,
              category: s.category,
              status: AppointmentStatus.reschedule,
              scheduledAt: s.scheduledAt,
              mode: s.mode,
              meetingId: s.meetingId,
            );
          }
          return s;
        }).toList();

        final filtered = currentState.currentCategory == null
            ? updated
            : updated
                  .where((s) => s.category == currentState.currentCategory)
                  .toList();

        emit(
          currentState.copyWith(
            allSchedules: updated,
            filteredSchedules: filtered,
          ),
        );
      } catch (e) {
        emit(ScheduleError("Couldn't reschedule appointment. Please try again."));
        emit(currentState);
      }
    }
  }
}
