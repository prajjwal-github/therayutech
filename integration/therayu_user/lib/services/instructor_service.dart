import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/yoga_models.dart';
import 'package:therayu_user/services/courses_service.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';

class InstructorService {
  final CoursesService _coursesService = CoursesService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 30);

  Future<Map<String, String>> _headersWithToken() async {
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

  Future<List<TopInstructorModel>> fetchTopInstructors() {
    return _coursesService.fetchTopInstructors();
  }

  Future<Map<String, dynamic>> getInstructorProfile(int instructorId) async {
    try {
      final userId = await _getUserId();
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/instructor/$instructorId'),
            headers: await _headersWithToken(),
          )
          .timeout(_timeout);

      debugPrint('Instructor profile response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load instructor profile: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
