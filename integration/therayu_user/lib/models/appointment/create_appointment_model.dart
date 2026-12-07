import 'package:therayu_user/utils/enums.dart';

class CreateAppointmentModel {
  final Consultation mode;
  final String dayOfWeek;
  final DateTime startTime;
  final double amount;
  final DateTime appointmentDateTime;

  CreateAppointmentModel({
    required this.mode,
    required this.dayOfWeek,
    required this.startTime,
    required this.amount,
    required this.appointmentDateTime,
  });

  CreateAppointmentModel copyWith({
    Consultation? mode,
    String? dayOfWeek,
    DateTime? startTime,
    double? amount,
    DateTime? appointmentDateTime,
  }) {
    return CreateAppointmentModel(
      mode: mode ?? this.mode,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      amount: amount ?? this.amount,
      appointmentDateTime: appointmentDateTime ?? this.appointmentDateTime,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "mode": mode.apiValue,
      "dayOfWeek": dayOfWeek,
      "startTime": startTime.toIso8601String(),
      "amount": amount,
      "appointmentDateTime": appointmentDateTime.toIso8601String(),
    };
  }
}
