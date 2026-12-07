import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/lab/lab_appointment_request_model.dart';
import 'package:therayu_user/models/lab/lab_model.dart';
import 'package:therayu_user/models/lab/lab_test_model.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';

class LabService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 15);

  Future<int> _getUserId() async {
    final raw = await _storage.read(key: 'userId');
    var id = int.tryParse(raw ?? '');
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id == null || id <= 0) id = await SessionService.instance.ensureUserId();
    if (id == null || id <= 0) throw Exception('User not authenticated');
    return id;
  }

  Future<Map<String, String>> _authHeaders() async {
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

  Future<List<LabModel>> getLabs({int page = 0, int size = 20}) async {
    try {
      final uri = Uri.parse(
        '${AppConstant.baseLabUrl}/api/lab/list?page=$page&size=$size',
      );
      final response = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);

      debugPrint('Labs list: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        List<dynamic> list;
        if (body is List) {
          list = body;
        } else if (body is Map && body.containsKey('content')) {
          list = body['content'] as List<dynamic>;
        } else {
          list = [];
        }
        return list
            .map((e) => LabModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load labs: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<LabTestModel>> getLabTests(int labId) async {
    try {
      final uri = Uri.parse('${AppConstant.baseLabUrl}/api/lab/$labId/tests');
      final response = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);

      debugPrint('Lab tests: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list
            .map((e) => LabTestModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load lab tests: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> bookLabAppointment(LabAppointmentRequestModel req) async {
    try {
      final userId = await _getUserId();
      final uri = Uri.parse(
        '${AppConstant.baseUserUrl}/api/user/$userId/lab/appointment',
      );
      final response = await http
          .post(
            uri,
            headers: await _authHeaders(),
            body: jsonEncode(req.toJson()),
          )
          .timeout(_timeout);

      debugPrint('Book lab: ${response.statusCode} ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Booking failed: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
