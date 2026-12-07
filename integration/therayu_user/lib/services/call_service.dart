import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';

class CallInfo {
  final String meetingId;
  final String wsUrl;
  CallInfo({required this.meetingId, required this.wsUrl});
}

class CallService {
  static const _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 10);

  static Future<Map<String, String>> _authHeaders() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Fetches meetingId + wsUrl for an appointment.
  /// Doctor must have already called POST /api/call/start/{id}.
  static Future<CallInfo> getCallInfo(int appointmentId) async {
    final raw = await _storage.read(key: 'userId');
    var userId = int.tryParse(raw ?? '');
    if (userId == null || userId <= 0) {
      userId = await SessionService.instance.ensureUserId();
    }
    if (userId == null || userId <= 0) throw Exception('User not authenticated');
    final url = Uri.parse(
      '${AppConstant.baseUserUrl}/api/user/$userId/appointment/$appointmentId/call-info',
    );
    final response = await http.get(url, headers: await _authHeaders()).timeout(_timeout);
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return CallInfo(meetingId: body['meetingId'] as String, wsUrl: body['wsUrl'] as String);
    }
    throw Exception('Failed to get call info: ${response.body}');
  }

  /// Call this after login to register the device FCM token with the backend.
  static Future<void> saveFcmToken(int userId, String fcmToken) async {
    final url = Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/fcm-token');
    await http
        .put(url,
            headers: await _authHeaders(),
            body: jsonEncode({'fcmToken': fcmToken}))
        .timeout(_timeout);
  }
}
