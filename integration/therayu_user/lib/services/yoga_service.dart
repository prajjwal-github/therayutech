// ─────────────────────────────────────────────────────────────
// lib/services/yoga_api_service.dart
// ─────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/yoga_models.dart';
import 'package:therayu_user/services/api_client.dart';
import 'package:therayu_user/utils/constants.dart';

class YogaApiException implements Exception {
  final String message;
  final int? statusCode;
  const YogaApiException(this.message, {this.statusCode});

  @override
  String toString() => 'YogaApiException($statusCode): $message';
}

class YogaApiService {
  static String get _baseUrl => '${AppConstant.baseUserUrl}/api/user';

  // Routed through ApiClient: token attach, uniform timeout, 401 refresh+retry.
  Future<Map<String, dynamic>> _get(String path) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await ApiClient.instance.get(uri);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> _post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await ApiClient.instance.post(
      uri,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    // Decode defensively — error bodies may be empty or non-JSON.
    dynamic decoded;
    try {
      decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (_) {
      decoded = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return decoded;
      throw YogaApiException('Unexpected response format',
          statusCode: response.statusCode);
    }

    final serverMessage = (decoded is Map && decoded['message'] != null)
        ? decoded['message'].toString()
        : 'Unexpected error (${response.statusCode})';

    throw YogaApiException(serverMessage, statusCode: response.statusCode);
  }


  /// GET /api/user/{userId}/session
  Future<SessionResponseModel> getTopSessions(int userId) async {
    final json = await _get('/$userId/session');
    return SessionResponseModel.fromJson(json);
  }

  /// GET /api/user/session/{sessionId}
  Future<SessionDetailsModel> getSessionDetails(int sessionId) async {
    final json = await _get('/session/$sessionId');
    return SessionDetailsModel.fromJson(json);
  }

  /// POST /api/user/{userId}/session/{sessionId}
  Future<YogaEnrollmentResponseModel> enrollToSession(
    int userId,
    int sessionId, {
    Map<String, dynamic> razorpayPayload = const {},
  }) async {
    final json = await _post(
      '/$userId/session/$sessionId',
      body: razorpayPayload,
    );
    return YogaEnrollmentResponseModel.fromJson(json);
  }

  /// GET /api/user/{userId}/sessions
  Future<UserYogaSessionResponseModel> getUserSessions(int userId) async {
    final json = await _get('/$userId/sessions');
    return UserYogaSessionResponseModel.fromJson(json);
  }
}