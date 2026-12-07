import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/prescription_model.dart';

void main() {
  group('PrescriptionModel', () {
    test('fromJson parses all fields correctly', () {
      final json = {
        'id': 1,
        'medicineName': 'Ibuprofen 400mg',
        'dosage': '1 tablet',
        'frequency': 'Twice daily',
        'durationDays': 7,
        'instructions': 'After meals',
        'prescribedDate': '2026-05-23',
      };
      final model = PrescriptionModel.fromJson(json);
      expect(model.id, 1);
      expect(model.medicineName, 'Ibuprofen 400mg');
      expect(model.dosage, '1 tablet');
      expect(model.frequency, 'Twice daily');
      expect(model.durationDays, 7);
      expect(model.instructions, 'After meals');
      expect(model.prescribedDate, '2026-05-23');
    });

    test('fromJson uses defaults for missing fields', () {
      final json = {'id': 2};
      final model = PrescriptionModel.fromJson(json);
      expect(model.id, 2);
      expect(model.medicineName, '');
      expect(model.dosage, '');
      expect(model.frequency, '');
      expect(model.durationDays, 0);
      expect(model.instructions, '');
      expect(model.prescribedDate, '');
    });

    test('fromJson uses 0 for null id', () {
      final json = {'medicineName': 'Aspirin'};
      final model = PrescriptionModel.fromJson(json);
      expect(model.id, 0);
      expect(model.medicineName, 'Aspirin');
    });

    test('fromJson handles empty map', () {
      final model = PrescriptionModel.fromJson({});
      expect(model.id, 0);
      expect(model.medicineName, '');
      expect(model.durationDays, 0);
    });
  });
}
