import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/clinical_notes_model.dart';
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/utils/demo_data.dart';

class ClinicalNotesService {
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

  Future<int> _drId() async {
    final s = await _storage.read(key: 'doctorId') ?? '0';
    var id = int.tryParse(s) ?? 0;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id <= 0) id = await SessionService.instance.ensureDoctorId() ?? 0;
    return id;
  }

  /// Returns null if no notes exist for the appointment (404).
  Future<ClinicalNotesModel?> fetchClinicalNotes(int appointmentId) async {
    if (useDemoData) return demoClinicalNotes(appointmentId);
    final drId = await _drId();
    final url = '$_base/$drId/appointment/$appointmentId/report';
    debugPrint('fetchClinicalNotes: $url');
    final response = await http
        .get(Uri.parse(url), headers: await _headers())
        .timeout(_timeout);
    debugPrint('fetchClinicalNotes status: ${response.statusCode}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ClinicalNotesModel.fromJson(data as Map<String, dynamic>);
    }
    if (response.statusCode == 404) return null;
    throw Exception('Failed to load clinical notes: ${response.statusCode}');
  }
}
