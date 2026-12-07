import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

class PrescriptionService {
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

  Future<void> addPrescription({
    required int appointmentId,
    required String medicineName,
    String? dosage,
    String? frequency,
    int? durationDays,
    String? instructions,
  }) async {
    final drId = await _drId();
    final url = '$_base/$drId/appointment/$appointmentId/prescription';
    debugPrint('addPrescription: $url');
    final response = await http
        .post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode({
            'medicineName': medicineName,
            if (dosage != null && dosage.isNotEmpty) 'dosage': dosage,
            if (frequency != null && frequency.isNotEmpty) 'frequency': frequency,
            if (durationDays != null) 'durationDays': durationDays,
            if (instructions != null && instructions.isNotEmpty) 'instructions': instructions,
          }),
        )
        .timeout(_timeout);
    debugPrint('addPrescription status: ${response.statusCode}');
    if (response.statusCode != 200) {
      throw Exception(
          'Failed to add prescription (${response.statusCode}): ${response.body}');
    }
  }
}
