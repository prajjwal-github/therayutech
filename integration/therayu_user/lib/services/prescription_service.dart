import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/prescription_model.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';

class PrescriptionService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 10);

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

  Future<List<PrescriptionModel>> getPrescriptions() async {
    try {
      final userId = await _getUserId();
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/prescriptions'),
            headers: await _headersWithToken(),
          )
          .timeout(_timeout);

      debugPrint('Prescriptions response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => PrescriptionModel.fromJson(e)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load prescriptions: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
