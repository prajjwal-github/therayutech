import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

final _baseDoctorUrl = doctorServerIP;

class CallStartResponse {
  final int appointmentId;
  final String meetingId;
  final String wsUrl;
  final String role;

  CallStartResponse({
    required this.appointmentId,
    required this.meetingId,
    required this.wsUrl,
    required this.role,
  });

  factory CallStartResponse.fromJson(Map<String, dynamic> json) {
    return CallStartResponse(
      appointmentId: json['appointmentId'] as int,
      meetingId: json['meetingId'] as String,
      wsUrl: json['wsUrl'] as String,
      role: json['role'] as String,
    );
  }
}

class CallApiService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<CallStartResponse> startCall(int appointmentId) async {
    final url = Uri.parse('$_baseDoctorUrl/api/call/start/$appointmentId');
    final response = await http
        .post(url, headers: await _authHeaders())
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return CallStartResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to start call: ${response.body}');
  }

  static Future<void> endCall(int appointmentId, {int durationSeconds = 0}) async {
    final url = Uri.parse(
        '$_baseDoctorUrl/api/call/end/$appointmentId?durationSeconds=$durationSeconds');
    await http
        .post(url, headers: await _authHeaders())
        .timeout(const Duration(seconds: 10));
  }
}
