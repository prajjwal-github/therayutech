import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/blocs/pill_reminder/pill_reminder_event.dart';
import 'package:therayu_user/blocs/pill_reminder/pill_reminder_state.dart';
import 'package:therayu_user/services/notification_service.dart';
import 'package:therayu_user/services/prescription_service.dart';

class PillBloc extends Bloc<PillEvent, PillState> {
  final PrescriptionService _prescriptionService = PrescriptionService();

  PillBloc() : super(PillLoading()) {
    on<LoadPrescriptions>(_onLoadPrescriptions);
    on<UpdatePillStatus>(_onUpdatePillStatus);
    on<UpdatePillTime>(_onUpdatePillTime);
  }

  Future<void> _onLoadPrescriptions(
    LoadPrescriptions event,
    Emitter<PillState> emit,
  ) async {
    emit(PillLoading());
    try {
      final prescriptions = await _prescriptionService.getPrescriptions();

      final pills = prescriptions.map((p) {
        final dateStr = p.prescribedDate.isNotEmpty
            ? _formatDate(p.prescribedDate)
            : 'Today';
        return <String, String>{
          'title': '${p.medicineName} ${p.dosage}',
          'subtitle': p.frequency,
          'time': '$dateStr • ${'${p.durationDays} days'}',
          'status': 'Scheduled',
        };
      }).toList();

      // Schedule daily reminders at 8 AM for each prescription. Cancel only
      // the pill range so appointment reminders are left intact.
      await NotificationService.cancelPillReminders();
      for (int i = 0; i < prescriptions.length; i++) {
        await NotificationService.scheduleDailyPillReminder(
          id: i + 1000,
          title: 'Medicine Reminder',
          body: 'Time to take ${prescriptions[i].medicineName} ${prescriptions[i].dosage}',
          hour: 8,
          minute: 0,
        );
      }

      emit(PillLoaded(pills: pills));
    } catch (e) {
      emit(PillError(e.toString()));
    }
  }

  void _onUpdatePillStatus(UpdatePillStatus event, Emitter<PillState> emit) {
    if (state is PillLoaded) {
      final updated = List<Map<String, String>>.from(
        (state as PillLoaded).pills,
      );
      updated[event.index]['status'] = event.status;
      emit(PillLoaded(pills: updated));
    }
  }

  Future<void> _onUpdatePillTime(
      UpdatePillTime event, Emitter<PillState> emit) async {
    if (state is! PillLoaded) return;
    final updated = List<Map<String, String>>.from(
      (state as PillLoaded).pills,
    );
    if (event.index < 0 || event.index >= updated.length) return;
    updated[event.index]['time'] = event.newTime;

    // Actually (re)schedule this pill's daily reminder at the chosen time —
    // previously only the label changed, so the reminder never moved.
    final id = 1000 + event.index;
    await NotificationService.cancelPillReminder(id);
    await NotificationService.scheduleDailyPillReminder(
      id: id,
      title: 'Medicine Reminder',
      body: 'Time to take ${updated[event.index]['title'] ?? 'your medicine'}',
      hour: event.hour,
      minute: event.minute,
    );

    emit(PillLoaded(pills: updated));
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('MMM dd').format(date);
    } catch (_) {
      return isoDate;
    }
  }
}
