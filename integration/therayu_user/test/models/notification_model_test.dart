import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/notification_model.dart';

void main() {
  group('NotificationModel.fromJson', () {
    test('parses all fields correctly', () {
      final json = {
        'id': 1,
        'title': 'Appointment Confirmed',
        'body': 'Your appointment has been confirmed by your doctor.',
        'deepLink': 'schedule',
        'isRead': false,
        'createdAt': '2026-05-23T10:00:00',
      };
      final model = NotificationModel.fromJson(json);
      expect(model.id, 1);
      expect(model.title, 'Appointment Confirmed');
      expect(model.body, 'Your appointment has been confirmed by your doctor.');
      expect(model.deepLink, 'schedule');
      expect(model.isRead, false);
      expect(model.createdAt, DateTime(2026, 5, 23, 10, 0));
    });

    test('defaults title and body to empty string when null', () {
      final json = <String, dynamic>{
        'id': 2,
        'isRead': true,
        'createdAt': '2026-05-23T10:00:00',
      };
      final model = NotificationModel.fromJson(json);
      expect(model.title, '');
      expect(model.body, '');
    });

    test('deepLink is null when absent', () {
      final json = <String, dynamic>{
        'id': 3,
        'title': 'Test',
        'body': 'Body',
        'isRead': false,
        'createdAt': '2026-05-23T10:00:00',
      };
      final model = NotificationModel.fromJson(json);
      expect(model.deepLink, isNull);
    });

    test('defaults isRead to false when null', () {
      final json = <String, dynamic>{
        'id': 4,
        'title': 'T',
        'body': 'B',
        'createdAt': '2026-05-23T10:00:00',
      };
      final model = NotificationModel.fromJson(json);
      expect(model.isRead, false);
    });

    test('copyWith correctly overrides isRead', () {
      final original = NotificationModel(
        id: 5,
        title: 'T',
        body: 'B',
        isRead: false,
        createdAt: DateTime(2026, 5, 23),
      );
      final updated = original.copyWith(isRead: true);
      expect(updated.isRead, true);
      expect(updated.id, 5);
      expect(updated.title, 'T');
    });
  });
}
