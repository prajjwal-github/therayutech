import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/city_model.dart';

void main() {
  group('CityModel', () {
    test('fromJson parses all fields correctly', () {
      final json = {
        'id': 42,
        'name': 'Pune',
        'district': 'Pune District',
        'state': 'Maharashtra',
      };
      final model = CityModel.fromJson(json);
      expect(model.id, 42);
      expect(model.name, 'Pune');
      expect(model.district, 'Pune District');
      expect(model.state, 'Maharashtra');
    });

    test('fromJson handles null district and state', () {
      final json = {'id': 1, 'name': 'Mumbai', 'district': null, 'state': null};
      final model = CityModel.fromJson(json);
      expect(model.id, 1);
      expect(model.district, isNull);
      expect(model.state, isNull);
    });

    test('displayName includes district when present', () {
      final model = CityModel(id: 1, name: 'Pune', district: 'Pune District');
      expect(model.displayName, 'Pune, Pune District');
    });

    test('displayName shows only city name when no district', () {
      final model = CityModel(id: 1, name: 'Mumbai');
      expect(model.displayName, 'Mumbai');
    });
  });
}
