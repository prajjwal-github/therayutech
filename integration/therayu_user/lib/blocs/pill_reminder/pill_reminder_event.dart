abstract class PillEvent {}

class LoadPrescriptions extends PillEvent {}

class UpdatePillStatus extends PillEvent {
  final int index;
  final String status;

  UpdatePillStatus(this.index, this.status);
}

class UpdatePillTime extends PillEvent {
  final int index;
  final String newTime;
  /// The actual time picked, so the reminder is really rescheduled (previously
  /// only the label changed and the notification stayed at the default hour).
  final int hour;
  final int minute;

  UpdatePillTime(this.index, this.newTime,
      {required this.hour, required this.minute});
}
