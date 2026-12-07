import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/utils/enums.dart';

void main() {
  group('ScheduleModel', () {
    group('categoryFromRole', () {
      test('INSTRUCTOR maps to yoga', () {
        expect(
          ScheduleModel.categoryFromRole('INSTRUCTOR'),
          AppointmentCategory.yoga,
        );
      });

      test('YOGA maps to yoga', () {
        expect(
          ScheduleModel.categoryFromRole('yoga'),
          AppointmentCategory.yoga,
        );
      });

      test('LAB maps to labScan', () {
        expect(
          ScheduleModel.categoryFromRole('LAB'),
          AppointmentCategory.labScan,
        );
      });

      test('DOCTOR maps to doctor', () {
        expect(
          ScheduleModel.categoryFromRole('DOCTOR'),
          AppointmentCategory.doctor,
        );
      });

      test('null maps to doctor (default)', () {
        expect(ScheduleModel.categoryFromRole(null), AppointmentCategory.doctor);
      });
    });

    group('statusFromString', () {
      test('CANCELLED maps to cancelled', () {
        expect(
          ScheduleModel.statusFromString('CANCELLED'),
          AppointmentStatus.cancelled,
        );
      });

      test('RESCHEDULE maps to reschedule', () {
        expect(
          ScheduleModel.statusFromString('RESCHEDULE'),
          AppointmentStatus.reschedule,
        );
      });

      test('CONFIRMED maps to confirmed', () {
        expect(
          ScheduleModel.statusFromString('CONFIRMED'),
          AppointmentStatus.confirmed,
        );
      });

      test('null maps to confirmed (default)', () {
        expect(
          ScheduleModel.statusFromString(null),
          AppointmentStatus.confirmed,
        );
      });
    });

    group('modeFromString', () {
      test('HOME_VISIT maps to homeConsult', () {
        expect(
          ScheduleModel.modeFromString('HOME_VISIT'),
          AppointmentMode.homeConsult,
        );
      });

      test('ONLINE maps to videoConsult', () {
        expect(
          ScheduleModel.modeFromString('ONLINE'),
          AppointmentMode.videoConsult,
        );
      });

      test('null maps to videoConsult (default)', () {
        expect(ScheduleModel.modeFromString(null), AppointmentMode.videoConsult);
      });
    });

    group('fromJson', () {
      test('parses full JSON correctly', () {
        final json = {
          'meetingId': 'meeting-123',
          'title': 'Physiotherapy Session',
          'name': 'Dr. Sharma',
          'role': 'DOCTOR',
          'appointmentStatus': 'CONFIRMED',
          'appointmentDate': '2026-05-23T10:00:00',
          'mode': 'ONLINE',
        };
        final model = ScheduleModel.fromJson(json);
        expect(model.id, 'meeting-123');
        expect(model.title, 'Physiotherapy Session');
        expect(model.providerName, 'Dr. Sharma');
        expect(model.category, AppointmentCategory.doctor);
        expect(model.status, AppointmentStatus.confirmed);
        expect(model.mode, AppointmentMode.videoConsult);
        expect(model.meetingId, 'meeting-123');
      });

      test('uses fallback id when meetingId is null', () {
        final json = {
          'title': 'Session',
          'name': 'Dr. A',
          'role': 'DOCTOR',
          'appointmentStatus': 'CONFIRMED',
          'appointmentDate': '2026-05-23T10:00:00',
          'mode': 'ONLINE',
        };
        final model = ScheduleModel.fromJson(json);
        expect(model.id, isNotEmpty);
      });
    });
  });
}
