import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/chat_message_model.dart';

void main() {
  group('ChatMessageModel.fromJson', () {
    test('parses all fields correctly', () {
      final json = {
        'id': 1,
        'senderRole': 'DOCTOR',
        'senderId': 42,
        'content': 'Hello, how are you feeling today?',
        'sentAt': '2026-05-23T10:30:00',
      };
      final model = ChatMessageModel.fromJson(json);
      expect(model.id, 1);
      expect(model.senderRole, 'DOCTOR');
      expect(model.senderId, 42);
      expect(model.content, 'Hello, how are you feeling today?');
      expect(model.sentAt, DateTime(2026, 5, 23, 10, 30));
    });

    test('defaults id to 0 when null', () {
      final json = {
        'senderRole': 'PATIENT',
        'senderId': 7,
        'content': 'Feeling much better',
        'sentAt': '2026-05-23T11:00:00',
      };
      final model = ChatMessageModel.fromJson(json);
      expect(model.id, 0);
    });

    test('defaults senderRole and content to empty string when null', () {
      final json = <String, dynamic>{};
      final model = ChatMessageModel.fromJson(json);
      expect(model.senderRole, '');
      expect(model.content, '');
      expect(model.senderId, 0);
    });

    test('defaults sentAt to now when null', () {
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      final json = {
        'id': 5,
        'senderRole': 'PATIENT',
        'senderId': 3,
        'content': 'Test',
      };
      final model = ChatMessageModel.fromJson(json);
      expect(model.sentAt.isAfter(before), isTrue);
    });

    test('PATIENT senderRole round-trips correctly', () {
      final json = {
        'id': 10,
        'senderRole': 'PATIENT',
        'senderId': 99,
        'content': 'My pain is reduced',
        'sentAt': '2026-05-22T09:00:00',
      };
      final model = ChatMessageModel.fromJson(json);
      expect(model.senderRole, 'PATIENT');
    });
  });
}
