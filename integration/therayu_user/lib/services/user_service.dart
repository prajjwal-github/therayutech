import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:therayu_user/models/responses/doctor_availability_model.dart';
import 'package:therayu_user/models/responses/doctor_profile_response_model.dart';
import 'package:therayu_user/models/responses/top_doctor_response_model.dart';
import 'package:therayu_user/services/api_client.dart';
import 'package:therayu_user/services/file_pick.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';

class UserService {
  static String get userBaseUrl => '${AppConstant.baseUserUrl}/api/user';
  final FlutterSecureStorage storage = FlutterSecureStorage();
  final Duration requestTimeoutDuration = const Duration(seconds: 30);

  http.Response Function() get timeoutMessage => () {
    return http.Response(
      'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
      408,
    );
  };

  // Headers
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get headers with authorization
  Future<Map<String, String>> headersWithToken() async {
    final token = await storage.read(key: "accessToken");
    debugPrint('Request: authorized');
    return {...headers, 'Authorization': 'Bearer $token'};
  }

  Future<bool> isTokenValid() async {
    String? tokenExpiry = await storage.read(key: 'expiresIn');
    if (tokenExpiry != null) {
      if (DateTime.parse(
        tokenExpiry,
      ).isAfter(DateTime.now().add(Duration(minutes: 1)))) {
        debugPrint("token is valid");
        return true;
      }
    }
    return false;
  }

  Future<TopDoctorResponseModel> getTopDoctors() async {
    try {
      final http.Response response = await ApiClient.instance.get(
        Uri.parse("$userBaseUrl/doctors"),
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        debugPrint("Response from top doctors endpoint 200: $jsonBody");
        if (jsonBody is List) {
          return TopDoctorResponseModel.fromList(jsonBody);
        } else if (jsonBody is Map<String, dynamic>) {
          return TopDoctorResponseModel.fromJson(jsonBody);
        }
        return TopDoctorResponseModel.fromList([]);
      } else if (response.statusCode == 401) {
        throw const UnauthorizedException();
      } else if (response.statusCode == 408) {
        throw Exception('Request timed out. Please try again.');
      } else {
        throw Exception('Failed to load doctors: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Paginated bookable-doctor list. `page` is 0-based, `limit` is the page
  /// size. Returns a Spring Page (content + `last`/`totalPages`) so the caller
  /// can drive infinite scroll. `filter` is an optional specialisation.
  Future<TopDoctorResponseModel> getDoctorsPage({
    int page = 0,
    int limit = 20,
    String? filter,
  }) async {
    final params = <String, String>{'limit': '$limit', 'page': '$page'};
    if (filter != null && filter.trim().isNotEmpty) params['filter'] = filter.trim();
    final uri =
        Uri.parse("$userBaseUrl/doctor").replace(queryParameters: params);
    final http.Response response = await ApiClient.instance.get(uri);
    if (response.statusCode == 200) {
      final jsonBody = jsonDecode(response.body);
      if (jsonBody is Map<String, dynamic>) {
        return TopDoctorResponseModel.fromJson(jsonBody);
      }
      if (jsonBody is List) return TopDoctorResponseModel.fromList(jsonBody);
      return TopDoctorResponseModel.fromList([]);
    } else if (response.statusCode == 401) {
      throw const UnauthorizedException();
    } else if (response.statusCode == 408) {
      throw Exception('Request timed out. Please try again.');
    } else {
      throw Exception('Failed to load doctors: ${response.statusCode}');
    }
  }

  Future<DoctorProfileResponseModel> getDoctorDetails(int doctorId) async {
    try {
      final http.Response response = await ApiClient.instance.get(
        Uri.parse("$userBaseUrl/doctor/$doctorId"),
      );

      debugPrint("doctor profile response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        return DoctorProfileResponseModel.fromJson(jsonBody);
      } else if (response.statusCode == 408) {
        throw Exception('Request timed out. Please try again.');
      } else {
        String msg = 'Failed to load doctor (${response.statusCode})';
        try {
          final err = jsonDecode(response.body);
          if (err is Map) msg = err['message'] ?? err['error'] ?? msg;
        } catch (_) {}
        throw Exception(msg);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Uploads a new profile picture for the patient.
  /// Endpoint: PUT api/user/{userId}/profile-pic
  Future<String> uploadProfilePic(int userId, XFile image) async {
    final token = await storage.read(key: 'accessToken');
    final uri = Uri.parse('$userBaseUrl/$userId/profile-pic');
    final request = http.MultipartRequest('PUT', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(
          await (await PickedUpload.fromXFile(image)).toMultipartFile('file'));
    final streamed = await request.send().timeout(requestTimeoutDuration);
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode == 200) return body;
    throw Exception('Failed to upload profile picture (${streamed.statusCode})');
  }

  /// Fetches the doctor's weekly availability schedule.
  /// Endpoint: GET api/user/doctors/{doctorId}/availability
  Future<List<DoctorAvailabilityModel>> getDoctorAvailability(
    int doctorId, {
    DateTime? date,
  }) async {
    try {
      final dateParam = date != null
          ? '?date=${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'
          : '';
      final http.Response response = await ApiClient.instance.get(
        Uri.parse("$userBaseUrl/doctors/$doctorId/availability$dateParam"),
      );
      debugPrint("doctor availability response: ${response.statusCode}");
      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
        final list = jsonBody['availability'] as List<dynamic>? ?? [];
        return list
            .map((item) => DoctorAvailabilityModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 408) {
        throw Exception('Request timed out. Please try again.');
      } else {
        String msg = 'Failed to load availability (${response.statusCode})';
        try {
          final err = jsonDecode(response.body);
          if (err is Map) msg = err['message'] ?? err['error'] ?? msg;
        } catch (_) {}
        throw Exception(msg);
      }
    } catch (e) {
      rethrow;
    }
  }
}
