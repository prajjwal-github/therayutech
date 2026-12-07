import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/services/file_pick.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// Lab reports for a patient, from the doctor's side: view what the patient
/// uploaded and share (upload) a report back with a description.
class LabReportService {
  static final String _base = '$doctorServerIP/api/doctor';
  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 40);

  Future<int> _drId() async {
    final s = await _storage.read(key: 'doctorId') ?? '0';
    var id = int.tryParse(s.trim()) ?? 0;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id <= 0) id = await SessionService.instance.ensureDoctorId() ?? 0;
    return id;
  }

  Future<String?> _token() => _storage.read(key: 'accessToken');

  /// All reports for a patient (patient-uploaded + doctor-uploaded).
  Future<List<Map<String, dynamic>>> getPatientReports(int userId) async {
    final drId = await _drId();
    final token = await _token();
    final res = await http.get(
      Uri.parse('$_base/$drId/user/$userId/reports'),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    ).timeout(_timeout);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load reports (${res.statusCode})');
  }

  /// Doctor shares a report with the patient. [reportName] is the description.
  Future<Map<String, dynamic>> uploadReport({
    required int userId,
    required PickedUpload file,
    String? reportName,
    String category = 'LAB',
    String type = 'Lab Report',
  }) async {
    final drId = await _drId();
    final token = await _token();
    final uri = Uri.parse('$_base/$drId/user/$userId/reports');
    final req = http.MultipartRequest('POST', uri)
      ..files.add(await file.toMultipartFile('file'))
      ..fields['category'] = category
      ..fields['type'] = type;
    if (reportName != null && reportName.isNotEmpty) {
      req.fields['reportName'] = reportName;
    }
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    debugPrint('uploadReport failed ${res.statusCode}: ${res.body}');
    throw Exception('Failed to upload report (${res.statusCode})');
  }
}
