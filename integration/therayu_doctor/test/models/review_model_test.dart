import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/doctor_app/models/review_model.dart';

void main() {
  group('ReviewModel.fromJson', () {
    test('parses all fields correctly', () {
      final json = {
        'userName': 'Alice',
        'comment': 'Great session!',
        'rating': 4.5,
        'profilePicUrl': 'https://example.com/pic.jpg',
        'age': 30,
      };

      final model = ReviewModel.fromJson(json);

      expect(model.userName, 'Alice');
      expect(model.comment, 'Great session!');
      expect(model.rating, 4.5);
      expect(model.profilePicture, 'https://example.com/pic.jpg');
      expect(model.age, 30);
    });

    test('falls back to profilePicture key when profilePicUrl is absent', () {
      final json = {
        'userName': 'Bob',
        'comment': 'Good.',
        'rating': 3.0,
        'profilePicture': 'https://example.com/bob.jpg',
      };

      final model = ReviewModel.fromJson(json);
      expect(model.profilePicture, 'https://example.com/bob.jpg');
    });

    test('age is null when not present in json', () {
      final json = {
        'userName': 'Carol',
        'comment': 'Nice.',
        'rating': 5.0,
        'profilePicUrl': '',
      };

      final model = ReviewModel.fromJson(json);
      expect(model.age, isNull);
    });

    test('handles null userName and comment gracefully', () {
      final json = {
        'userName': null,
        'comment': null,
        'rating': 0,
        'profilePicUrl': null,
      };

      final model = ReviewModel.fromJson(json);
      expect(model.userName, '');
      expect(model.comment, '');
      expect(model.profilePicture, '');
    });

    test('handles integer rating via num coercion', () {
      final json = {
        'userName': 'Dave',
        'comment': 'OK',
        'rating': 4,
        'profilePicUrl': '',
      };

      final model = ReviewModel.fromJson(json);
      expect(model.rating, 4.0);
    });
  });

  group('FeedBackModel.fromJson', () {
    Map<String, dynamic> wrapReviews(List<Map<String, dynamic>> reviews) {
      final sort = {'unsorted': true, 'sorted': false, 'empty': true};
      return {
        'content': reviews,
        'pageable': {
          'pageNumber': 0,
          'pageSize': 10,
          'sort': sort,
          'offset': 0,
          'paged': true,
          'unpaged': false,
        },
        'totalPages': 1,
        'totalElements': reviews.length,
        'last': true,
        'numberOfElements': reviews.length,
        'size': 10,
        'number': 0,
        'sort': sort,
        'first': true,
        'empty': reviews.isEmpty,
      };
    }

    test('parses content list with correct count', () {
      final json = wrapReviews([
        {'userName': 'A', 'comment': 'c1', 'rating': 5.0, 'profilePicUrl': ''},
        {'userName': 'B', 'comment': 'c2', 'rating': 4.0, 'profilePicUrl': ''},
      ]);

      final model = FeedBackModel.fromJson(json);
      expect(model.content.length, 2);
      expect(model.totalElements, 2);
    });

    test('empty content returns empty list', () {
      final json = wrapReviews([]);
      final model = FeedBackModel.fromJson(json);
      expect(model.content, isEmpty);
      expect(model.empty, isTrue);
    });
  });
}
