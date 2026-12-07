import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';

void main() {
  group('PhysioProfile.fromJson', () {
    test('does not render absent name parts as literal null text', () {
      final profile = PhysioProfile.fromJson({
        'firstName': 'Anita',
        'middleName': null,
        'lastName': null,
      });

      expect(profile.fullName, 'Anita');
    });

    test('returns a null full name when all name parts are absent', () {
      final profile = PhysioProfile.fromJson({});

      expect(profile.fullName, isNull);
      expect(profile.availableTimeSlot, isNull);
    });

    test('trims and joins all supplied name parts', () {
      final profile = PhysioProfile.fromJson({
        'firstName': ' Anita ',
        'middleName': ' K ',
        'lastName': ' Sharma ',
        'availableTimeSlot': [],
      });

      expect(profile.fullName, 'Anita K Sharma');
    });
  });
}
