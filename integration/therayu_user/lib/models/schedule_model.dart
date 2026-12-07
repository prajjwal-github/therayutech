import 'package:equatable/equatable.dart';
import 'package:therayu_user/utils/enums.dart';

enum AppointmentCategory { yoga, labScan, doctor }

class ScheduleModel extends Equatable {
  final String id;
  final int? appointmentId;
  final String title;
  final String providerName;
  final AppointmentCategory category;
  final AppointmentStatus status;
  final DateTime scheduledAt;
  final AppointmentMode mode;
  final String? meetingId;

  const ScheduleModel({
    required this.id,
    this.appointmentId,
    required this.title,
    required this.providerName,
    required this.category,
    required this.status,
    required this.scheduledAt,
    required this.mode,
    this.meetingId,
  });

  static AppointmentCategory categoryFromRole(String? role) {
    switch ((role ?? '').toUpperCase()) {
      case 'INSTRUCTOR':
      case 'YOGA':
        return AppointmentCategory.yoga;
      case 'LAB':
        return AppointmentCategory.labScan;
      default:
        return AppointmentCategory.doctor;
    }
  }

  static AppointmentStatus statusFromString(String? s) {
    switch ((s ?? '').toUpperCase()) {
      case 'PENDING':
        return AppointmentStatus.pending;
      case 'SCHEDULED':
        return AppointmentStatus.scheduled;
      case 'CONFIRMED':
        return AppointmentStatus.confirmed;
      case 'COMPLETED':
        return AppointmentStatus.completed;
      case 'CANCELLED':
        return AppointmentStatus.cancelled;
      case 'RESCHEDULE':
      case 'RESCHEDULED':
        return AppointmentStatus.reschedule;
      case 'REJECTED':
        return AppointmentStatus.rejected;
      case 'MISSED':
        return AppointmentStatus.missed;
      default:
        return AppointmentStatus.confirmed;
    }
  }

  static AppointmentMode modeFromString(String? s) {
    final upper = (s ?? '').toUpperCase();
    if (upper.contains('LAB')) return AppointmentMode.labVisit;
    if (upper.contains('GROUP')) return AppointmentMode.onlineGroup;
    // In-person / home / offline / clinic — handled face-to-face, no call.
    if (upper.contains('HOME') ||
        upper.contains('PERSON') ||
        upper.contains('CLINIC') ||
        upper == 'OFFLINE') {
      return AppointmentMode.homeConsult;
    }
    if (upper.contains('VIDEO') || upper == 'ONLINE') return AppointmentMode.videoConsult;
    return AppointmentMode.videoConsult;
  }

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['meetingId'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      appointmentId: (json['appointmentId'] as num?)?.toInt(),
      title: json['title'] as String? ?? '',
      providerName: json['name'] as String? ?? '',
      category: categoryFromRole(json['role'] as String?),
      status: statusFromString(json['appointmentStatus'] as String?),
      scheduledAt: json['appointmentDate'] != null
          ? DateTime.tryParse(json['appointmentDate'] as String) ?? DateTime.now()
          : DateTime.now(),
      mode: modeFromString(json['mode'] as String?),
      meetingId: json['meetingId'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    appointmentId,
    title,
    providerName,
    category,
    status,
    scheduledAt,
    mode,
    meetingId,
  ];
}
