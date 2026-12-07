import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/patient_model.dart';
import 'package:therayu_doctor/services/api_client.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'package:http/http.dart' as http;

class PatientService {
  static String baseUrl = "$doctorServerIP/api/doctor";
  final FlutterSecureStorage storage = FlutterSecureStorage();

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get headers with authorization
  Future<Map<String, String>> headersWithToken() async {
    final token = await storage.read(key: "accessToken");
    return {...headers, 'Authorization': 'Bearer $token'};
  }

  Future<List<PatientModel>> getAllPatients(String doctorId) async {
    if (useDemoData) return demoPatients;
    try {
      // final List<PatientModel> mockData = [
      //   PatientModel(
      //     id: '454565',
      //     patientName: 'Emily Carter',
      //     age: '56yrs',
      //     condition: 'Low back Pain',
      //     isNew: true,
      //     imageUrl: 'https://i.pravatar.cc/150?img=1',
      //   ),
      //   PatientModel(
      //     patientName: 'James Walker',
      //     id: '849845',
      //     age: '32yrs',
      //     condition: 'ACL Tear Recovery',
      //     isNew: false,
      //     imageUrl: 'https://i.pravatar.cc/150?img=12',
      //   ),
      //   PatientModel(
      //     patientName: 'Olivia Thompson',
      //     id: '123456',
      //     age: '68yrs',
      //     condition: 'Osteoarthritis',
      //     isNew: false,
      //     imageUrl: 'https://i.pravatar.cc/150?img=5',
      //   ),
      //   PatientModel(
      //     patientName: 'Michael Harris',
      //     id: '125634',
      //     age: '45yrs',
      //     condition: 'Cervical Spondylosis',
      //     isNew: true,
      //     imageUrl: 'https://i.pravatar.cc/150?img=13',
      //   ),
      //   PatientModel(
      //     patientName: 'Sophia Brooks',
      //     id: '456213',
      //     age: '12yrs',
      //     condition: 'Cerebral Palsy',
      //     isNew: false,
      //     imageUrl: 'https://i.pravatar.cc/150?img=9',
      //   ),
      //   PatientModel(
      //     patientName: 'William Scott',
      //     id: '452163',
      //     age: '60yrs',
      //     condition: 'Stroke Rehabilitation',
      //     isNew: true,
      //     imageUrl: 'https://i.pravatar.cc/150?img=14',
      //   ),
      // ];
      // return mockData;
      final http.Response response = await ApiClient.instance.get(
        Uri.parse("$baseUrl/$doctorId/patients"),
      );
      // Only decode on success — error bodies may be empty / non-JSON.
      if (response.statusCode == 200) {
        // Cache so the doctor can still see their patients with no connection.
        await storage.write(key: _cacheKey(doctorId), value: response.body);
        return _parsePatients(response.body);
      }
      throw Exception('Failed to load patients (${response.statusCode})');
    } catch (e) {
      // Offline / server unreachable — fall back to the last-known patient list
      // instead of dead-ending with an error.
      final cached = await storage.read(key: _cacheKey(doctorId));
      if (cached != null && cached.isNotEmpty) {
        try {
          return _parsePatients(cached);
        } catch (_) {
          // Corrupt cache — fall through and surface the original error.
        }
      }
      rethrow;
    }
  }

  static String _cacheKey(String doctorId) => 'cache_patients_$doctorId';

  List<PatientModel> _parsePatients(String body) {
    final jsonBody = jsonDecode(body);
    final List<dynamic> jsonPatients =
        jsonBody is Map ? (jsonBody['patients'] ?? const []) : (jsonBody as List);
    return jsonPatients
        .map((p) => PatientModel.fromJson(p as Map<String, dynamic>))
        .toList();
  }
}
