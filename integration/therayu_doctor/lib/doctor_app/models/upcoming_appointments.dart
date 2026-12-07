import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:intl/intl.dart';

// models
enum AppointmentStatus { upcoming, completed, missed }

enum AppointmentMode { online, inPerson, homeVisit }

class Appointment {
  final int id;
  final int patientId;
  final String patientName;
  final String patientImageUrl;
  final DateTime appointmentDateTime;
  final int duration;
  final String complaint;
  final AppointmentStatus status;
  final AppointmentMode mode;
  final String meetingId;
  final String rawStatus;
  final String? cancellationReason;

  Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientImageUrl,
    required this.appointmentDateTime,
    required this.duration,
    required this.complaint,
    required this.status,
    required this.mode,
    required this.meetingId,
    this.rawStatus = '',
    this.cancellationReason,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? '').toString().toUpperCase();
    final apptTime =
        DateTime.tryParse(json['appointmentDateTime']?.toString() ?? '') ??
            DateTime.now();
    AppointmentStatus status;
    switch (rawStatus.toLowerCase()) {
      case 'scheduled':
      case 'confirmed':
      case 'pending':
      case 'reschedule':
      case 'rescheduled':
        status = AppointmentStatus.upcoming;
        break;
      case 'completed':
        status = AppointmentStatus.completed;
        break;
      // Cancelled / rejected are no longer active — keep them OUT of the
      // Upcoming tab (they were falling through 'default' to upcoming) and
      // group them with Missed/history instead.
      case 'missed':
      case 'cancelled':
      case 'rejected':
        status = AppointmentStatus.missed;
        break;
      default:
        status = AppointmentStatus.upcoming;
    }

    // Once an upcoming appointment's time has clearly passed (start + 1h grace)
    // without being completed, drop it out of Upcoming and into Missed/History.
    if (status == AppointmentStatus.upcoming &&
        apptTime.add(const Duration(hours: 1)).isBefore(DateTime.now())) {
      status = AppointmentStatus.missed;
    }

    AppointmentMode mode;
    switch ((json['mode'] ?? '').toString().toLowerCase()) {
      case 'online':
        mode = AppointmentMode.online;
        break;
      // Backend uses ONLINE / OFFLINE (SlotMode). "OFFLINE" + clinic/in-person
      // variants are all face-to-face → no video call.
      case 'offline':
      case 'in_person':
      case 'inperson':
      case 'clinic':
        mode = AppointmentMode.inPerson;
        break;
      case 'home_visit':
      case 'home':
        mode = AppointmentMode.homeVisit;
        break;
      default:
        mode = AppointmentMode.online;
    }

    return Appointment(
      id: json['appointmentId'],
      patientId: json['patientId'],
      patientName: json['patientName']?.toString() ?? 'Unknown',
      patientImageUrl: json['profilePicUrl'] ?? "",
      appointmentDateTime: apptTime,
      duration: json['duration'],
      complaint: '',
      status: status,
      mode: mode,
      meetingId: json['meetingId'] ?? "",
      rawStatus: rawStatus,
      cancellationReason: (json['cancellationReason'] as String?)?.trim().isEmpty ?? true
          ? null
          : (json['cancellationReason'] as String?)?.trim(),
    );
  }
}

class DateSlot {
  final DateTime date;
  final String dayName;
  final int appointmentCount;

  DateSlot({
    required this.date,
    required this.dayName,
    required this.appointmentCount,
  });
}

// helpers

class AppointmentHelper {
  // mock data
  static List<Appointment> getMockAppointments() {
    return [1, 2, 3, 4, 5]
        .map(
          (i) => Appointment(
            id: i,
            patientId: i + 1,
            patientName: 'Cris Doe',
            patientImageUrl: UpcomingAppointmentsScreen.profile,
            appointmentDateTime: DateTime.now().subtract(
              Duration(minutes: (10 * i) % 60),
            ),
            duration: 30,
            complaint: 'Shoulder pain',
            status: AppointmentStatus.values[i % 3],
            mode: AppointmentMode.values[i % 3],
            meetingId: "test123",
          ),
        )
        .toList();
  }

  // date utilities
  static List<DateSlot> generateDateSlots() {
    final List<DateSlot> slots = [];
    final DateTime today = DateTime.now();

    for (int i = 0; i < 7; i++) {
      final DateTime date = today.add(Duration(days: i));
      slots.add(
        DateSlot(
          date: date,
          dayName: getDayName(date.weekday),
          appointmentCount: 0,
        ),
      );
    }
    return slots;
  }

  static String getDayName(int weekday) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[weekday - 1];
  }

  static bool isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static String formatAppointmentTime(DateTime dateTime) {
    final now = DateTime.now();

    if (isSameDate(dateTime, now)) {
      return "Today, ${DateFormat("hh:mm a").format(dateTime)}";
    }

    if (isSameDate(dateTime, now.add(const Duration(days: 1)))) {
      return "Tomorrow, ${DateFormat("hh:mm a").format(dateTime)}";
    }

    return DateFormat("dd/MM, hh:mm a").format(dateTime);
  }

  static String getTimeRemaining(DateTime appointmentTime) {
    final now = DateTime.now();
    final difference = appointmentTime.difference(now);

    if (difference.isNegative || now == appointmentTime) {
      return "Started";
    }

    final minutes = difference.inMinutes;
    final hours = difference.inHours;

    if (minutes < 60) {
      return "in $minutes min${minutes > 1 ? 's' : ''}";
    }

    return "in $hours hr${hours > 1 ? 's' : ''}";
  }

  static bool isAppointmentStarted(DateTime appointmentTime) {
    return DateTime.now().isAfter(appointmentTime) ||
        DateTime.now().isAtSameMomentAs(appointmentTime);
  }

  static SvgPicture getAppointmentModeIcon(AppointmentMode mode) {
    switch (mode) {
      case AppointmentMode.online:
        return SvgPicture.asset(
          UpcomingAppointmentsScreen.onlineIcon,
          width: 9,
          height: 7,
        );
      case AppointmentMode.inPerson:
        return SvgPicture.asset(
          UpcomingAppointmentsScreen.inClinicIcon,
          width: 8,
          height: 7,
        );
      case AppointmentMode.homeVisit:
        return SvgPicture.asset(
          UpcomingAppointmentsScreen.homeVisitIcon,
          width: 6,
          height: 8,
        );
    }
  }
}
