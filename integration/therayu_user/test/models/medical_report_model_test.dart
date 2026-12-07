import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/models/user_profile/medical_report_model.dart';

void main() {
  group('MedicalReportModel', () {
    test('fromJson parses ASSESSMENT category correctly', () {
      final json = {
        'id': 10,
        'reportName': 'Physiotherapy Assessment',
        'type': 'Physiotherapy Assessment',
        'documentCategory': 'ASSESSMENT',
        'reportDate': '2026-05-23',
        'verifiedByDoctor': true,
      };
      final model = MedicalReportModel.fromJson(json);
      expect(model.type, 'Physiotherapy Assessment');
      expect(model.documentCategory, 'ASSESSMENT');
      expect(model.reportedBy, 'Verified by Doctor');
      expect(model.verifiedByDoctor, isTrue);
    });

    test('fromJson uses reportName as type when type field is absent', () {
      final json = {
        'id': 1,
        'reportName': 'Blood Test',
        'documentCategory': 'LAB',
        'reportDate': '2026-05-20',
        'verifiedByDoctor': false,
      };
      final model = MedicalReportModel.fromJson(json);
      expect(model.type, 'Blood Test');
      expect(model.reportedBy, 'Pending Verification');
    });

    test('fromJson handles null verifiedByDoctor as false', () {
      final json = {
        'id': 2,
        'reportName': 'X-Ray',
        'documentCategory': 'IMAGING',
        'reportDate': '2026-05-10',
      };
      final model = MedicalReportModel.fromJson(json);
      expect(model.verifiedByDoctor, isNull);
      expect(model.reportedBy, 'Pending Verification');
    });

    test('fromJson parses reportDate as DateTime', () {
      final json = {
        'id': 3,
        'reportName': 'Ayurvedic Assessment',
        'documentCategory': 'ASSESSMENT',
        'reportDate': '2026-05-15',
        'verifiedByDoctor': true,
      };
      final model = MedicalReportModel.fromJson(json);
      expect(model.date!.year, 2026);
      expect(model.date!.month, 5);
      expect(model.date!.day, 15);
    });

    test('fromJson leaves date null when reportDate is absent', () {
      final json = {'id': 4, 'reportName': 'Test', 'documentCategory': 'LAB'};
      final model = MedicalReportModel.fromJson(json);
      expect(model.date, isNull);
    });
  });
}
