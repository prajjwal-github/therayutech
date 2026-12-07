import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/community_post_model.dart';

void main() {
  group('CommunityPostModel.fromJson', () {
    test('parses all fields correctly', () {
      final json = {
        'id': 1,
        'userId': 42,
        'userName': 'Priya Sharma',
        'content': 'Feeling much better after 3 weeks of physio!',
        'createdAt': '2026-05-23T09:00:00',
      };
      final model = CommunityPostModel.fromJson(json);
      expect(model.id, 1);
      expect(model.userId, 42);
      expect(model.userName, 'Priya Sharma');
      expect(model.content, 'Feeling much better after 3 weeks of physio!');
      expect(model.createdAt, DateTime(2026, 5, 23, 9, 0));
    });

    test('defaults id and userId to 0 when null', () {
      final json = {
        'userName': 'Test User',
        'content': 'Hello',
        'createdAt': '2026-05-23T09:00:00',
      };
      final model = CommunityPostModel.fromJson(json);
      expect(model.id, 0);
      expect(model.userId, 0);
    });

    test('defaults userName to Patient when null', () {
      final json = <String, dynamic>{
        'id': 2,
        'userId': 5,
        'content': 'Some content',
        'createdAt': '2026-05-23T09:00:00',
      };
      final model = CommunityPostModel.fromJson(json);
      expect(model.userName, 'Patient');
    });

    test('defaults content to empty string when null', () {
      final json = <String, dynamic>{
        'id': 3,
        'userId': 1,
        'userName': 'A',
        'createdAt': '2026-05-23T09:00:00',
      };
      final model = CommunityPostModel.fromJson(json);
      expect(model.content, '');
    });

    test('defaults createdAt to now when null', () {
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      final json = <String, dynamic>{
        'id': 4,
        'userId': 1,
        'userName': 'B',
        'content': 'Hi',
      };
      final model = CommunityPostModel.fromJson(json);
      expect(model.createdAt.isAfter(before), isTrue);
    });
  });
}
