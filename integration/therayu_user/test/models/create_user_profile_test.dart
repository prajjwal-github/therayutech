import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/create_user_profile.dart';

void main() {
  group('UserProfileData.toJson — patient save payload', () {
    test('emits keys the backend UserProfileReqDTO expects', () {
      final data = UserProfileData(
        firstName: 'Asha',
        middleName: 'K',
        lastName: 'Rao',
        dob: DateTime.utc(1990, 5, 20),
        gender: 'FEMALE',
        occupation: 'Teacher',
        bloodGroup: 'O+',
        heightCm: 165,
        weightKg: 58,
        currentMedication: 'Metformin 500mg',
        pastSurgeries: 'Appendectomy 2019',
        addressLine1: '12 MG Road',
        addressLine2: 'Indiranagar',
        cityId: 7,
        pincode: '560038',
      );

      final json = data.toJson();

      // Personal fields
      expect(json['firstName'], 'Asha');
      expect(json['middleName'], 'K');
      expect(json['lastName'], 'Rao');
      expect(json['sex'], 'FEMALE'); // backend column is `sex`
      expect(json['occupation'], 'Teacher');
      expect(json['bloodGroup'], 'O+');
      expect(json['dob'], '1990-05-20T00:00:00.000Z');

      // Height/weight must be ints (DB columns are integer)
      expect(json['height'], 165);
      expect(json['weight'], 58);
      expect(json['height'], isA<int>());
      expect(json['weight'], isA<int>());

      // Medical background
      expect(json['currentMedication'], 'Metformin 500mg');
      expect(json['pastSurgeries'], 'Appendectomy 2019');

      // Nested address object matches AddressReqDTO
      final address = json['address'] as Map<String, dynamic>;
      expect(address['addressLine1'], '12 MG Road');
      expect(address['addressLine2'], 'Indiranagar');
      expect(address['cityId'], 7);
      expect(address['pincode'], '560038');
    });

    test('omits optional empty medical fields but keeps address object', () {
      const data = UserProfileData(firstName: 'Sam', gender: 'MALE');
      final json = data.toJson();

      expect(json.containsKey('currentMedication'), isFalse);
      expect(json.containsKey('pastSurgeries'), isFalse);
      expect(json.containsKey('height'), isFalse);
      expect(json.containsKey('weight'), isFalse);
      expect(json['address'], isA<Map<String, dynamic>>());
      expect((json['address'] as Map)['cityId'], isNull);
    });

    test('round-trips height/weight through fromJson', () {
      final json = {
        'firstName': 'Asha',
        'lastName': 'Rao',
        'sex': 'FEMALE',
        'height': 165,
        'weight': 58,
        'bloodGroup': 'O+',
      };
      final model = UserProfileData.fromJson(json);
      expect(model.firstName, 'Asha');
      expect(model.lastName, 'Rao');
      expect(model.gender, 'FEMALE');
      expect(model.heightCm, 165);
      expect(model.weightKg, 58);
      expect(model.bloodGroup, 'O+');
    });
  });
}
