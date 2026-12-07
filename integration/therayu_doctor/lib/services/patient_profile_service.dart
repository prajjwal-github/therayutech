import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/utils/demo_data.dart';

class PatientProfileService {
  static final String _base = '$doctorServerIP/api/doctor';

  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 15);

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<PatientProfileModel> fetchPatientProfile(int drId, int userId) async {
    if (useDemoData) return demoPatientProfile(userId);
    final url = '$_base/$drId/user/$userId';
    final cacheKey = 'patient_cache_${drId}_$userId';
    debugPrint('fetchPatientProfile: $url');

    http.Response response;
    try {
      response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
    } catch (e) {
      // No connectivity / timeout — serve the last cached copy so the doctor
      // can view patient data offline (CR #25).
      final cached = await _storage.read(key: cacheKey);
      if (cached != null) {
        debugPrint('Offline: serving cached patient profile $cacheKey');
        return PatientProfileModel.fromJson(jsonDecode(cached));
      }
      rethrow;
    }

    if (response.statusCode == 200) {
      // Cache the fresh copy for offline use.
      await _storage.write(key: cacheKey, value: response.body);
      return PatientProfileModel.fromJson(jsonDecode(response.body));
    }
    // On a server error, fall back to cache if we have one.
    final cached = await _storage.read(key: cacheKey);
    if (cached != null) {
      return PatientProfileModel.fromJson(jsonDecode(cached));
    }
    throw Exception(
      'Failed to load patient profile: ${response.statusCode} ${response.body}',
    );
  }
}
