import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/home_model.dart';

void main() {
  group('HomeModel', () {
    test('fromJson with full data parses correctly', () {
      final json = {
        'userName': 'Vaibhav',
        'progress': {
          'physiotherapy': {
            'painLevel': 5.0,
            'mobility': 'GOOD',
            'painReductionPercentage': 20.0,
          },
          'yoga': {
            'progressLevel': 'BEGINNER',
            'totalCompletionPercentage': 40.0,
            'totalCourses': 3,
            'completedCourses': 1,
          },
        },
        'upcomingAppointments': [
          {
            'title': 'Physio Session',
            'providerName': 'Dr. Sharma',
            'role': 'DOCTOR',
            'status': 'CONFIRMED',
            'appointmentDate': '2026-05-24T10:00:00',
            'mode': 'ONLINE',
            'meetingId': 'abc-123',
          },
        ],
        'recommendedExercises': [
          {
            'name': 'Knee Flexion',
            'duration': 30,
            'reps': 10,
          },
        ],
      };

      final model = HomeModel.fromJson(json);
      expect(model.userName, 'Vaibhav');
      expect(model.progress, isNotNull);
      expect(model.progress!.painLevel, 5.0);
      expect(model.progress!.mobility, 'GOOD');
      expect(model.upcomingAppointments.length, 1);
      expect(model.upcomingAppointments.first.title, 'Physio Session');
      expect(model.recommendedExercises.length, 1);
      expect(model.recommendedExercises.first.name, 'Knee Flexion');
    });

    test('fromJson with empty lists defaults to empty collections', () {
      final json = <String, dynamic>{
        'userName': null,
        'progress': null,
        'upcomingAppointments': <dynamic>[],
        'recommendedExercises': <dynamic>[],
      };
      final model = HomeModel.fromJson(json);
      expect(model.userName, isNull);
      expect(model.progress, isNull);
      expect(model.upcomingAppointments, isEmpty);
      expect(model.recommendedExercises, isEmpty);
    });

    test('fromJson handles missing keys gracefully', () {
      final json = <String, dynamic>{};
      final model = HomeModel.fromJson(json);
      expect(model.upcomingAppointments, isEmpty);
      expect(model.recommendedExercises, isEmpty);
    });
  });

  group('HomeAppointment', () {
    test('fromJson parses appointment date correctly', () {
      final json = {
        'title': 'Consultation',
        'providerName': 'Dr. Mehta',
        'role': 'DOCTOR',
        'status': 'SCHEDULED',
        'appointmentDate': '2026-05-25T09:30:00',
        'mode': 'IN_PERSON',
      };
      final appt = HomeAppointment.fromJson(json);
      expect(appt.appointmentDate, isNotNull);
      expect(appt.appointmentDate!.year, 2026);
      expect(appt.appointmentDate!.month, 5);
      expect(appt.appointmentDate!.day, 25);
    });
  });
}
