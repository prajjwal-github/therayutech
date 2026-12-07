import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/review/review_state.dart';
import 'package:therayu_doctor/doctor_app/models/review_model.dart';
import 'package:therayu_doctor/services/doctor_services.dart';

// ─── Fake service ─────────────────────────────────────────────────────────────

class _FakeDoctorServices extends DoctorServices {
  bool shouldThrow = false;
  String? lastDoctorId;

  @override
  Future<FeedBackModel> getReviews(String doctorId) async {
    if (shouldThrow) throw Exception('Network error');
    lastDoctorId = doctorId;
    return _makeEmptyFeedback();
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

FeedBackModel _makeEmptyFeedback({List<ReviewModel>? reviews}) {
  final sort = SortModel(unsorted: true, sorted: false, empty: true);
  return FeedBackModel(
    content: reviews ?? [],
    pageable: PageAbleModel(
      pageNumber: 0,
      pageSize: 10,
      sort: sort,
      offset: 0,
      paged: true,
      unpaged: false,
    ),
    totalPages: 0,
    totalElements: 0,
    last: true,
    numberOfElements: 0,
    size: 10,
    number: 0,
    sort: sort,
    first: true,
    empty: true,
  );
}

ReviewBloc _makeBloc({
  _FakeDoctorServices? fake,
  String doctorId = '42',
}) {
  return ReviewBloc(
    doctorServices: fake ?? _FakeDoctorServices(),
    getDoctorId: () async => doctorId,
  );
}

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  group('ReviewBloc — LoadReviews', () {
    test('emits Loading then Loaded on success', () async {
      final fake = _FakeDoctorServices();
      final bloc = _makeBloc(fake: fake);

      final states = <ReviewState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(LoadReviews());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<ReviewLoading>());
      expect(states[1], isA<ReviewLoaded>());

      await sub.cancel();
      bloc.close();
    });

    test('passes the resolved doctorId to the service', () async {
      final fake = _FakeDoctorServices();
      final bloc = _makeBloc(fake: fake, doctorId: '99');

      bloc.add(LoadReviews());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(fake.lastDoctorId, '99');

      bloc.close();
    });

    test('Loaded state contains the reviews returned by the service', () async {
      final reviews = [
        ReviewModel(
          userName: 'Alice',
          comment: 'Great!',
          rating: 5.0,
          profilePicture: '',
          age: 30,
        ),
      ];
      // Override to return seeded reviews
      final bloc = ReviewBloc(
        getDoctorId: () async => '1',
        doctorServices: _SeedFakeDoctorServices(reviews: reviews),
      );

      final states = <ReviewState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(LoadReviews());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[1], isA<ReviewLoaded>());
      final loaded = states[1] as ReviewLoaded;
      expect(loaded.feedBack.content.length, 1);
      expect(loaded.feedBack.content.first.userName, 'Alice');
      expect(loaded.feedBack.content.first.age, 30);

      await sub.cancel();
      bloc.close();
    });

    test('emits Error when service throws', () async {
      final fake = _FakeDoctorServices()..shouldThrow = true;
      final bloc = _makeBloc(fake: fake);

      final states = <ReviewState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(LoadReviews());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states[0], isA<ReviewLoading>());
      expect(states[1], isA<ReviewError>());

      await sub.cancel();
      bloc.close();
    });
  });
}

class _SeedFakeDoctorServices extends DoctorServices {
  final List<ReviewModel> reviews;
  _SeedFakeDoctorServices({required this.reviews});

  @override
  Future<FeedBackModel> getReviews(String doctorId) async =>
      _makeEmptyFeedback(reviews: reviews);
}
