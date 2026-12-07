import 'package:intl/intl.dart';

class ScheduleModel {
  final String? title;
  final String? name;
  final String? role;
  final String? appointmentStatus;
  final String? appointmentDate;
  final String? mode;
  final String? meetingId;

  ScheduleModel({
    this.title,
    this.name,
    this.role,
    this.appointmentStatus,
    this.appointmentDate,
    this.mode,
    this.meetingId,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      title: json['title'],
      name: json['name'],
      role: json['role'],
      appointmentStatus: json['appointmentStatus'],
      appointmentDate: json['appointmentDate'],
      mode: json['mode'],
      meetingId: json['meetingId'],
    );
  }

  String get dateLabel {
    if (appointmentDate == null) return '—';
    final dt = DateTime.tryParse(appointmentDate!);
    if (dt == null) return appointmentDate!;
    return DateFormat('d MMM yyyy').format(dt);
  }

  String get monthLabel {
    if (appointmentDate == null) return '—';
    final dt = DateTime.tryParse(appointmentDate!);
    if (dt == null) return '—';
    return DateFormat('MMM').format(dt).toUpperCase();
  }

  String get dayLabel {
    if (appointmentDate == null) return '—';
    final dt = DateTime.tryParse(appointmentDate!);
    if (dt == null) return '—';
    return dt.day.toString();
  }
}
