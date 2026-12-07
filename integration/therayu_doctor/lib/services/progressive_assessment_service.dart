import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// CR14: progressive (follow-up) assessment.
class ProgressiveAssessmentService {
  static final String _base = '$doctorServerIP/api/doctor';
  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 20);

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

  /// Whether the progressive form should be offered (2nd+ visit for patient).
  Future<bool> isEligible(int appointmentId) async {
    final drId = await _drId();
    try {
      final res = await http
          .get(
            Uri.parse(
                '$_base/$drId/appointment/$appointmentId/progressive-assessment/eligible'),
            headers: await _headers(),
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return data['eligible'] == true;
      }
    } catch (_) {}
    return false;
  }

  /// Existing progressive assessment for this appointment, or null.
  Future<Map<String, dynamic>?> fetch(int appointmentId) async {
    final drId = await _drId();
    final res = await http
        .get(
          Uri.parse('$_base/$drId/appointment/$appointmentId/progressive-assessment'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null; // 204 = none saved yet
  }

  /// Previous-visit baseline (prior progressive, else the initial assessment)
  /// for the comparison panel. Null when there's nothing prior (204).
  Future<Map<String, dynamic>?> fetchPrevious(int appointmentId) async {
    final drId = await _drId();
    try {
      final res = await http
          .get(
            Uri.parse(
                '$_base/$drId/appointment/$appointmentId/progressive-assessment/previous'),
            headers: await _headers(),
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<void> save(int appointmentId, Map<String, dynamic> body) async {
    final drId = await _drId();
    final res = await http
        .post(
          Uri.parse('$_base/$drId/appointment/$appointmentId/progressive-assessment'),
          headers: await _headers(),
          body: jsonEncode(body),
        )
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Failed to save progressive assessment (${res.statusCode})');
    }
  }
}
