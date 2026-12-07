import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';

void main() {
  group('Appointment.fromJson', () {
    Map<String, dynamic> baseJson() => {
          'appointmentId': 101,
          'patientId': 55,
          'patientName': 'John Doe',
          'profilePicUrl': '',
          'appointmentDateTime': '2026-05-23T10:00:00',
          'duration': 30,
          'mode': 'online',
          'meetingId': 'meet-abc',
        };

    test('SCHEDULED status maps to AppointmentStatus.upcoming', () {
      final json = baseJson()..['status'] = 'SCHEDULED';
      final appt = Appointment.fromJson(json);
      expect(appt.status, AppointmentStatus.upcoming);
      expect(appt.rawStatus, 'SCHEDULED');
    });

    test('CONFIRMED status maps to AppointmentStatus.upcoming', () {
      final json = baseJson()..['status'] = 'CONFIRMED';
      final appt = Appointment.fromJson(json);
      expect(appt.status, AppointmentStatus.upcoming);
      expect(appt.rawStatus, 'CONFIRMED');
    });

    test('COMPLETED status maps to AppointmentStatus.completed', () {
      final json = baseJson()..['status'] = 'COMPLETED';
      final appt = Appointment.fromJson(json);
      expect(appt.status, AppointmentStatus.completed);
      expect(appt.rawStatus, 'COMPLETED');
    });

    test('MISSED status maps to AppointmentStatus.missed', () {
      final json = baseJson()..['status'] = 'MISSED';
      final appt = Appointment.fromJson(json);
      expect(appt.status, AppointmentStatus.missed);
      expect(appt.rawStatus, 'MISSED');
    });

    test('rawStatus is uppercase regardless of input case', () {
      final json = baseJson()..['status'] = 'scheduled';
      final appt = Appointment.fromJson(json);
      expect(appt.rawStatus, 'SCHEDULED');
    });

    test('ONLINE mode maps to AppointmentMode.online', () {
      final json = baseJson()..['mode'] = 'online';
      final appt = Appointment.fromJson(json);
      expect(appt.mode, AppointmentMode.online);
    });

    test('in_person mode maps to AppointmentMode.inPerson', () {
      final json = baseJson()..['mode'] = 'in_person';
      final appt = Appointment.fromJson(json);
      expect(appt.mode, AppointmentMode.inPerson);
    });

    test('home_visit mode maps to AppointmentMode.homeVisit', () {
      final json = baseJson()..['mode'] = 'home_visit';
      final appt = Appointment.fromJson(json);
      expect(appt.mode, AppointmentMode.homeVisit);
    });

    test('parses id, patientId, name, and dateTime correctly', () {
      final json = baseJson()..['status'] = 'CONFIRMED';
      final appt = Appointment.fromJson(json);
      expect(appt.id, 101);
      expect(appt.patientId, 55);
      expect(appt.patientName, 'John Doe');
      expect(appt.appointmentDateTime.year, 2026);
      expect(appt.meetingId, 'meet-abc');
    });

    test('missing profilePicUrl defaults to empty string', () {
      final json = baseJson()
        ..['status'] = 'SCHEDULED'
        ..remove('profilePicUrl');
      final appt = Appointment.fromJson(json);
      expect(appt.patientImageUrl, '');
    });
  });

  group('AppointmentHelper', () {
    test('isSameDate returns true for same day', () {
      final d1 = DateTime(2026, 5, 23, 9, 0);
      final d2 = DateTime(2026, 5, 23, 14, 30);
      expect(AppointmentHelper.isSameDate(d1, d2), isTrue);
    });

    test('isSameDate returns false for different days', () {
      final d1 = DateTime(2026, 5, 23);
      final d2 = DateTime(2026, 5, 24);
      expect(AppointmentHelper.isSameDate(d1, d2), isFalse);
    });

    test('isAppointmentStarted returns true for past time', () {
      final pastTime = DateTime.now().subtract(const Duration(minutes: 10));
      expect(AppointmentHelper.isAppointmentStarted(pastTime), isTrue);
    });

    test('isAppointmentStarted returns false for future time', () {
      final futureTime = DateTime.now().add(const Duration(hours: 2));
      expect(AppointmentHelper.isAppointmentStarted(futureTime), isFalse);
    });
  });
}
