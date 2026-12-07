import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/city_model.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// Looks up cities from the doctor API (`GET /api/cities?query=`), backed by
/// the shared city table — same data the user app uses.
class CityService {
  static final String _baseUrl = '$doctorServerIP/api/cities';
  static const Duration _timeout = Duration(seconds: 15);

  Future<List<CityModel>> getCities(String query) async {
    try {
      final token = await AuthService.getToken();
      final uri = Uri.parse(_baseUrl).replace(queryParameters: {'query': query});
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body
            .map((e) => CityModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('CityService.getCities failed: $e');
      return [];
    }
  }
}
