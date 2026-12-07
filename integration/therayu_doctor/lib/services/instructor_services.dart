import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/api_client.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';

class InstructorServices {
  static final String doctorBaseUrl = "$doctorServerIP/api/doctor";
  static final String instructorBaseUrl = "$doctorServerIP/api/instructor";
  final FlutterSecureStorage storage = FlutterSecureStorage();
  final Duration requestTimeoutDuration = const Duration(seconds: 5);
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
    return {...headers, 'Authorization': 'Bearer $token'};
  }

  Future<http.Response> getUserDetails({required int userId}) async {
    int doctorId = int.parse(await storage.read(key: "doctorId") ?? '0');
    return ApiClient.instance.get(
      Uri.parse("$doctorBaseUrl/$doctorId/user/$userId"),
    );
  }

  Future<Map<String, dynamic>> getYogaDashboard() async {
    final instructorId = await storage.read(key: "doctorId");
    if (instructorId == null) throw "Please Sign In Again!";
    final response = await http
        .get(
          Uri.parse("$instructorBaseUrl/$instructorId/dashboard"),
          headers: await headersWithToken(),
        )
        .timeout(requestTimeoutDuration, onTimeout: timeoutMessage);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw jsonDecode(response.body).toString();
  }

  Future<Map<String, dynamic>> getInstructorProfile() async {
    final instructorId = await storage.read(key: "doctorId");
    if (instructorId == null) throw "Please Sign In Again!";
    final response = await http
        .get(
          Uri.parse("$instructorBaseUrl/$instructorId/profile"),
          headers: await headersWithToken(),
        )
        .timeout(requestTimeoutDuration, onTimeout: timeoutMessage);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw jsonDecode(response.body).toString();
  }

  Future<Map<String, dynamic>> getInstructorFinance() async {
    final instructorId = await storage.read(key: "doctorId");
    if (instructorId == null) throw "Please Sign In Again!";
    final response = await http
        .get(
          Uri.parse("$instructorBaseUrl/$instructorId/finance"),
          headers: await headersWithToken(),
        )
        .timeout(requestTimeoutDuration, onTimeout: timeoutMessage);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw jsonDecode(response.body).toString();
  }

  Future<List<Map<String, dynamic>>> getInstructorSuggestions() async {
    final instructorId = await storage.read(key: "doctorId");
    if (instructorId == null) throw "Please Sign In Again!";
    final response = await http
        .get(
          Uri.parse("$instructorBaseUrl/$instructorId/suggestions"),
          headers: await headersWithToken(),
        )
        .timeout(requestTimeoutDuration, onTimeout: timeoutMessage);
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List)
          .cast<Map<String, dynamic>>();
    }
    throw jsonDecode(response.body).toString();
  }

  Future<http.Response> saveInstructorProfile(
    YogaProfileData instructorProfile,
  ) async {
    debugPrint(instructorProfile.toString());
    // 1. Prepare the URL and create the MultipartRequest
    final uri = Uri.parse("$instructorBaseUrl/save-profile");
    var request = http.MultipartRequest('POST', uri);

    // 2. Add the Authorization Header
    request.headers.addAll(await headersWithToken());

    // 3. Create a map of the doctor profile data, excluding the file URLs

    // 4. Add the JSON data as a string field
    request.fields['instructorProfile'] = json.encode(
      instructorProfile.toJson(),
    );
    debugPrint("json data = ${json.encode(instructorProfile.toJson())}");

    // 5. Add profile picture if it exists (assuming profilePicURL is a File path when not yet uploaded)
    if (instructorProfile.profilePic != null) {
      try {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profilePic',
            instructorProfile.profilePic?.path ?? "",
            // You can also specify content type if needed
            // contentType: MediaType('image', 'jpeg'),
          ),
        );
      } catch (e) {
        debugPrint('Error adding profile picture: $e');
        // Handle error appropriately
      }
    }

    try {
      //6. Send the request and get the response
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // 7. Return the response
      return response;
    } catch (e) {
      debugPrint("Exception ----------------------------------------- \n $e");
      throw Exception('Failed to save doctor profile: $e');
    }
  }

  // Future<http.Response> doctorDashboard() async {
  //   int doctorId = int.parse(await storage.read(key: "doctorId") ?? '0');
  //   debugPrint(
  //     "form doctor service calling dashboard api with doctor id $doctorId with type as ${doctorId.runtimeType}",
  //   );
  //   http.Response response = await http.get(
  //     Uri.parse("$doctorBaseUrl/$doctorId/dashboard"),
  //     headers: await headersWithToken(),
  //   );
  //   return response;
  // }

  Future<bool> isTokenValid() async {
    String? tokenExpiry = await storage.read(key: 'expiresIn');
    // if token is valid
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
}
