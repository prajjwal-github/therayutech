import 'dart:convert';
import 'package:flutter/rendering.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/api_client.dart';
import 'package:therayu_doctor/utils/constants.dart';

class TimeslotRepository {
  static String baseUrl = doctorServerIP;

  // Routed through ApiClient: uniform timeout, auth header from secure storage,
  // and automatic refresh-and-retry on 401. The [token] param is retained for
  // call-site compatibility but the client now supplies the bearer token.

  /// Create or update time slots
  Future<http.Response> createOrUpdateSlots({
    required int doctorId,
    required String token,
    required Map<String, dynamic> requestBody,
  }) async {
    debugPrint(
      "Calling $baseUrl/api/doctor/$doctorId/availability : with data \n${jsonEncode(requestBody)}",
    );
    return ApiClient.instance.put(
      Uri.parse('$baseUrl/api/doctor/$doctorId/availability'),
      body: jsonEncode(requestBody),
    );
  }

  /// Get all doctor's clinics/addresses
  Future<http.Response> getDoctorClinics({
    required int doctorId,
    required String token,
  }) async {
    return ApiClient.instance.get(
      Uri.parse('$baseUrl/api/doctor/$doctorId/clinic'),
    );
  }

  /// Get specific availability slot
  Future<http.Response> getAvailabilitySlot({
    required int doctorId,
    required String token,
    required int availabilityId,
  }) async {
    return ApiClient.instance.get(
      Uri.parse('$baseUrl/api/doctor/$doctorId/availability/$availabilityId'),
    );
  }

  /// Get all availability slots for a doctor
  Future<http.Response> getAllAvailabilitySlots({
    required int doctorId,
    required String token,
  }) async {
    return ApiClient.instance.get(
      Uri.parse('$baseUrl/api/doctor/$doctorId/availability'),
    );
  }
}
