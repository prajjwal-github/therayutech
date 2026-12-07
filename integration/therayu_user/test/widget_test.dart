// Smoke test — verifies the app can be imported and key model imports resolve.
// Full widget tests require a running device; model tests cover logic coverage.
import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/city_model.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/models/home_model.dart';

void main() {
  test('CityModel smoke test', () {
    final m = CityModel(id: 1, name: 'Test City');
    expect(m.displayName, 'Test City');
  });

  test('ScheduleModel smoke test', () {
    expect(
      ScheduleModel.categoryFromRole('DOCTOR'),
      AppointmentCategory.doctor,
    );
  });

  test('HomeModel smoke test', () {
    final m = HomeModel.fromJson({});
    expect(m.upcomingAppointments, isEmpty);
  });
}
