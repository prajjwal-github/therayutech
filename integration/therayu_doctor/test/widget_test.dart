// Smoke test — verifies doctor app imports and key model logic.
import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';

void main() {
  test('Appointment status smoke test', () {
    final json = {
      'appointmentId': 1,
      'patientId': 2,
      'patientName': 'Test',
      'profilePicUrl': '',
      'appointmentDateTime': '2026-05-23T10:00:00',
      'duration': 30,
      'mode': 'online',
      'meetingId': 'test-id',
      'status': 'CONFIRMED',
    };
    final appt = Appointment.fromJson(json);
    expect(appt.status, AppointmentStatus.upcoming);
    expect(appt.rawStatus, 'CONFIRMED');
  });
}
