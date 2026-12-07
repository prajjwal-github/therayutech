import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

class AssignExerciseService {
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

  /// Assign exercises and/or meditations for an appointment.
  ///
  /// CR10: meditations live in the `library` table (not `exercise`), so they
  /// are sent as a separate `meditationIds` list — passing them as exerciseIds
  /// would reference the wrong table.
  Future<void> assignTreatmentPlan({
    required int appointmentId,
    List<int> exerciseIds = const [],
    List<int> meditationIds = const [],
    String? planName,
    int? durationWeeks,
    String? frequency,
    String? contraindications,
    String? notes,
    List<Map<String, dynamic>> sessions = const [],
  }) async {
    final drId = await _drId();
    final url = '$_base/$drId/appointment/$appointmentId/treatment-plan';
    debugPrint('assignTreatmentPlan: $url');
    final response = await http
        .post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode({
            'exerciseIds': exerciseIds,
            if (meditationIds.isNotEmpty) 'meditationIds': meditationIds,
            if (planName != null) 'planName': planName,
            if (durationWeeks != null) 'durationWeeks': durationWeeks,
            if (frequency != null) 'frequency': frequency,
            if (contraindications != null) 'contraindications': contraindications,
            if (notes != null) 'notes': notes,
            if (sessions.isNotEmpty) 'sessions': sessions,
          }),
        )
        .timeout(_timeout);
    debugPrint('assignTreatmentPlan status: ${response.statusCode}');
    if (response.statusCode != 200) {
      throw Exception(
          'Failed to assign treatment plan (${response.statusCode}): ${response.body}');
    }
  }
}
