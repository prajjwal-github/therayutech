// lib/services/courses_service.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/yoga_models.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';

class CoursesService {
  static String get _baseUrl => '${AppConstant.baseUserUrl}/api/user';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Duration _timeout = const Duration(seconds: 30);

  Future<Map<String, String>> _headersWithToken() async {
    final expiresIn = await _storage.read(key: 'expiresIn');
    if (expiresIn == null ||
        DateTime.tryParse(expiresIn)
                ?.isBefore(DateTime.now().add(const Duration(minutes: 1))) !=
            false) {
      throw const UnauthorizedException();
    }
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<int> _getUserId() async {
    final raw = await _storage.read(key: 'userId');
    var id = int.tryParse(raw ?? '');
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id == null || id <= 0) id = await SessionService.instance.ensureUserId();
    if (id == null || id <= 0) throw Exception('User not authenticated');
    return id;
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final headers = await _headersWithToken();
    final uri = Uri.parse('$_baseUrl$path');
    final response = await http
        .get(uri, headers: headers)
        .timeout(_timeout, onTimeout: () => http.Response('Request timed out', 408));

    debugPrint('CoursesService GET $uri → ${response.statusCode}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 408) {
      throw Exception('Request timed out. Please try again.');
    }

    String msg;
    try {
      final body = jsonDecode(response.body);
      msg = (body is Map && body['message'] != null)
          ? body['message'] as String
          : 'Request failed (${response.statusCode})';
    } catch (_) {
      msg = 'Request failed (${response.statusCode})';
    }
    throw Exception(msg);
  }

  // ──────────────────────────────────────────────────────────────
  // CoursesBloc calls → TopCourseModel / TopInstructorModel
  // (matches courses_state and courses_screen)
  // ──────────────────────────────────────────────────────────────

  Future<List<TopCourseModel>> fetchTopCourses() async {
    final userId = await _getUserId();
    final json = await _get('/$userId/session');
    final list = json['topCourses'] as List<dynamic>? ?? [];
    return list
        .map((e) => TopCourseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TopInstructorModel>> fetchTopInstructors() async {
    final userId = await _getUserId();
    final json = await _get('/$userId/session');
    final list = json['topInstructors'] as List<dynamic>? ?? [];
    return list
        .map((e) => TopInstructorModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TopCourseModel>> fetchRecommendedCourses() async {
    final userId = await _getUserId();
    final json = await _get('/$userId/session');
    final list = json['recommendedCourses'] as List<dynamic>? ?? [];
    return list
        .map((e) => TopCourseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ──────────────────────────────────────────────────────────────
  // ActiveCoursesBloc calls → UserOngoingSessionModel / UserPastSessionModel
  // (matches active_courses_state and active_courses_screen)
  // ──────────────────────────────────────────────────────────────

  Future<List<UserOngoingSessionModel>> fetchActiveCourses() async {
    final userId = await _getUserId();
    final json = await _get('/$userId/sessions');
    final list = json['ongoing'] as List<dynamic>? ?? [];
    return list
        .map((e) => UserOngoingSessionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserPastSessionModel>> fetchPastCourses() async {
    final userId = await _getUserId();
    final json = await _get('/$userId/sessions');
    final list = json['past'] as List<dynamic>? ?? [];
    return list
        .map((e) => UserPastSessionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}