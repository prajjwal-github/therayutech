import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/doctor_earnings.dart';
import 'package:therayu_doctor/doctor_app/models/create_affiliation.dart';
import 'package:therayu_doctor/doctor_app/models/earning/doctor_earning_model.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/review_model.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/services/api_client.dart';
import 'package:therayu_doctor/services/session_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_doctor/services/file_pick.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/utils/demo_data.dart';
import 'package:therayu_doctor/utils/exceptions.dart';

class DoctorServices {
  static String doctorBaseUrl = "$doctorServerIP/api/doctor";
  static String affiliationsBaseUrl = "$doctorServerIP/api/affiliations";
  final FlutterSecureStorage storage = FlutterSecureStorage();
  final Duration requestTimeoutDuration = const Duration(seconds: 10);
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
    final expiresIn = await storage.read(key: 'expiresIn');
    if (expiresIn == null ||
        DateTime.tryParse(expiresIn)
                ?.isBefore(DateTime.now().add(const Duration(minutes: 1))) !=
            false) {
      throw const UnauthorizedException();
    }
    final token = await storage.read(key: "accessToken");
    return {...headers, 'Authorization': 'Bearer $token'};
  }

  Future<int> _getDoctorId() async {
    final raw = await storage.read(key: 'doctorId');
    var id = int.tryParse(raw ?? '');
    // Self-heal: fetch + cache the id when it isn't stored yet (fresh login,
    // register → complete-profile → dashboard, profile update, deep link, web)
    // rather than hard-failing the dashboard load until a manual refresh.
    if (id == null || id <= 0) id = await SessionService.instance.ensureDoctorId();
    if (id == null || id <= 0) throw StateError('Doctor not authenticated');
    return id;
  }

  /// Upload/replace the doctor's profile photo. Returns true on success.
  ///
  /// Takes the picked [XFile] rather than a dart:io File: on the web there is
  /// no File to build, only the bytes behind a blob: URL.
  Future<bool> updateProfilePic(XFile image) async {
    final doctorId = await _getDoctorId();
    final token = await storage.read(key: 'accessToken');
    final uri = Uri.parse('$doctorBaseUrl/$doctorId/profile-pic');
    final req = http.MultipartRequest('PUT', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(
          await (await PickedUpload.fromXFile(image)).toMultipartFile('file'));
    final resp = await req.send();
    return resp.statusCode >= 200 && resp.statusCode < 300;
  }

  Future<http.Response> getUserDetails({required int userId}) async {
    int doctorId = await _getDoctorId();
    final cacheKey = 'cache_patient_${doctorId}_$userId';
    try {
      final response = await ApiClient.instance.get(
        Uri.parse("$doctorBaseUrl/$doctorId/user/$userId"),
      );
      if (response.statusCode == 200) {
        // Cache so the doctor can still open this patient with no connection.
        await storage.write(key: cacheKey, value: response.body);
      }
      return response;
    } catch (e) {
      // Offline — serve the last-known patient record instead of failing.
      final cached = await storage.read(key: cacheKey);
      if (cached != null && cached.isNotEmpty) {
        return http.Response(cached, 200,
            headers: {'content-type': 'application/json'});
      }
      rethrow;
    }
  }

  /// Register this device's FCM token so the backend can push notifications
  /// (calls, appointments, messages, documents) even when the app is closed.
  Future<void> registerDeviceToken(String token) async {
    final int doctorId = await _getDoctorId();
    await ApiClient.instance.put(
      Uri.parse("$doctorBaseUrl/$doctorId/fcm-token"),
      body: jsonEncode({'fcmToken': token}),
    );
  }

  Future<void> updateAppointmentStatus(int appointmentId, String status) async {
    final int doctorId = await _getDoctorId();
    final response = await ApiClient.instance.patch(
      Uri.parse("$doctorBaseUrl/$doctorId/appointment/$appointmentId/status"),
      body: jsonEncode(status),
    );
    if (response.statusCode != 200) {
      throw Exception('Status update failed (${response.statusCode}): ${response.body}');
    }
  }

  // fetch appointments for a specific date
  Future<List<Appointment>> fetchAppointmentsForDate(DateTime date) async {
    if (useDemoData) return demoAppointmentsForDate(date);
    final String dateParam = date.toIso8601String().split('T').first;
    final int doctorId = await _getDoctorId();
    final uri = Uri.parse(
      "$doctorBaseUrl/$doctorId/appointment",
    ).replace(queryParameters: {"appointmentDate": dateParam});

    final response = await ApiClient.instance.get(uri);
    debugPrint(
      "Response from fetch appointment : ${response.statusCode} : ${response.body}",
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List<dynamic> list = (body is List)
          ? body
          : (body is Map && body['data'] is List
                ? body['data'] as List
                : <dynamic>[]);
      return list
          .whereType<Map<String, dynamic>>()
          .map((e) => Appointment.fromJson(e))
          .toList();
    }
    if (response.statusCode == 404) {
      return [];
    }
    throw Exception(
      'Failed to fetch appointments (${response.statusCode}): ${response.body}',
    );
  }

  /// Fetch ALL of the doctor's appointments (no date filter) — used by the
  /// dashboard so upcoming appointments across days (online AND offline) are
  /// visible, not just today's (CR #31).
  Future<List<Appointment>> fetchAllAppointments() async {
    if (useDemoData) return demoAppointmentsForDate(DateTime.now());
    final int doctorId = await _getDoctorId();
    final uri = Uri.parse("$doctorBaseUrl/$doctorId/appointment");
    final response = await ApiClient.instance.get(uri);
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List<dynamic> list = (body is List)
          ? body
          : (body is Map && body['data'] is List ? body['data'] as List : <dynamic>[]);
      return list
          .whereType<Map<String, dynamic>>()
          .map((e) => Appointment.fromJson(e))
          .toList();
    }
    if (response.statusCode == 404) return [];
    throw Exception('Failed to fetch appointments (${response.statusCode})');
  }

  Future<PhysioProfile> getDoctorProfile() async {
    if (useDemoData) return demoPhysioProfile;
    http.Response response = await ApiClient.instance.get(
      Uri.parse('$doctorBaseUrl/${await _getDoctorId()}'),
    );

    debugPrint(
      "from doctor service get doctor profile : \n${response.statusCode}  ${response.body}",
    );
    if (response.statusCode == 200) {
      return PhysioProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw const AuthException();
    } else if (response.statusCode == 404) {
      throw const NotFoundException('Doctor profile not found.');
    } else {
      throw Exception('Failed to load doctor profile (${response.statusCode})');
    }
  }

  Future<http.Response> saveDoctorProfile(
    UpdateDoctorProfileData doctorProfile,
  ) async {
    debugPrint(doctorProfile.toString());
    // Prepare the URL and create the MultipartRequest
    final uri = Uri.parse("$doctorBaseUrl/save-profile");
    var request = http.MultipartRequest('POST', uri);

    // Add the Authorization Header
    final token = await storage.read(key: "accessToken");
    request.headers.addAll({"Authorization": "Bearer $token"});
    List<int> refactoredAffiliations =
        doctorProfile.affiliations?.map((affiliation) {
          return affiliation.id;
        }).toList() ??
        [];

    // Only include fields that were explicitly set — nulls are omitted so
    // partial saves (e.g. editing only experience) don't clobber other fields.
    final doctorProfileMap = <String, dynamic>{
      if (doctorProfile.firstName != null) "firstName": doctorProfile.firstName,
      if (doctorProfile.middleName != null) "middleName": doctorProfile.middleName,
      if (doctorProfile.lastName != null) "lastName": doctorProfile.lastName,
      if (doctorProfile.dob != null)
        "dob": doctorProfile.dob!.toIso8601String().split("T").first,
      if (doctorProfile.gender != null) "gender": doctorProfile.gender,
      if (doctorProfile.about != null) "about": doctorProfile.about,
      if (doctorProfile.speciality != null) "speciality": doctorProfile.speciality,
      if (doctorProfile.panCardNumber != null) "panCardNumber": doctorProfile.panCardNumber,
      if (doctorProfile.languagesSpoken != null) "languagesSpoken": doctorProfile.languagesSpoken,
      if (doctorProfile.experience != null) "experience": int.tryParse(doctorProfile.experience!) ?? doctorProfile.experience,
      if (doctorProfile.qualification != null) "qualification": doctorProfile.qualification,
      if (doctorProfile.college != null) "college": doctorProfile.college,
      if (refactoredAffiliations.isNotEmpty) "affiliations": refactoredAffiliations,
      if (doctorProfile.registrationNumber != null) "registrationNumber": doctorProfile.registrationNumber,
      if (doctorProfile.registrationCouncil != null) "registrationCouncil": doctorProfile.registrationCouncil,
      if (doctorProfile.registrationYear != null) "registrationYear": doctorProfile.registrationYear,
      if (doctorProfile.accountHolder != null) "accountHolder": doctorProfile.accountHolder,
      if (doctorProfile.accountNumber != null) "accountNumber": doctorProfile.accountNumber,
      if (doctorProfile.ifsc != null) "ifsc": doctorProfile.ifsc,
    };

    // Add the JSON data as a string field
    request.fields['doctorProfile'] = json.encode(doctorProfileMap);

    // Add profile picture if it exists (not supported on web)
    if (doctorProfile.profilePic != null && !kIsWeb) {
      try {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profilePic',
            doctorProfile.profilePic?.path ?? "",
          ),
        );
      } catch (e) {
        debugPrint('Error adding profile picture: $e');
      }
    }

    try {
      //6. Send the request and get the response (longer timeout for upload)
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      // 7. Return the response
      return response;
    } catch (e) {
      debugPrint("Exception ----------------------------------------- \n $e");
      throw Exception('Failed to save doctor profile: $e');
    }
  }

  Future<http.Response> doctorDashboard() async {
    if (useDemoData) return demoDashboardResponse();
    final int doctorId = await _getDoctorId();
    final http.Response response = await ApiClient.instance.get(
      Uri.parse("$doctorBaseUrl/$doctorId/dashboard"),
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const UnauthorizedException();
    }
    return response;
  }

  Future<http.Response> getAffiliations({
    required String affiliationIdOrName,
  }) async {
    http.Response response = await ApiClient.instance.get(
      Uri.parse('$affiliationsBaseUrl/search?keyword=$affiliationIdOrName'),
    );

    debugPrint(
      "from doctor service get affiliations : ${response.statusCode}  ${response.body}",
    );
    return response;
  }

  Future<List<Affiliation>> getAllAffiliations() async {
    if (useDemoData) return [];
    http.Response response = await ApiClient.instance.get(
      Uri.parse(affiliationsBaseUrl),
    );

    debugPrint(
      "from doctor service get all affiliations : ${response.statusCode} ${response.body}",
    );

    if (response.statusCode == 200) {
      // Decode the body as a List
      List<dynamic> body = json.decode(response.body);

      // Map each item in the list to an Affiliation object
      List<Affiliation> affiliations = body
          .map((dynamic item) => Affiliation.fromJson(item))
          .toList();

      return affiliations;
    } else {
      throw Exception("Failed to load affiliations");
    }
  }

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

  Future<DoctorEarningsDTO> getDoctorEarnings({
    required int doctorId,
    String period = "WEEKLY",
  }) async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('$doctorBaseUrl/$doctorId/finance/earning?period=$period'),
      );

      debugPrint(
        'Finance API Response: ${response.statusCode} - ${response.body}',
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return DoctorEarningsDTO.fromJson(jsonData);
      } else {
        throw Exception('Failed to load earnings: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching earnings: $e');
      rethrow;
    }
  }

  Future<http.Response> createAffiliation(CreateAffiliation affiliation) async {
    try {
      http.Response response = await ApiClient.instance.post(
        Uri.parse(affiliationsBaseUrl),
        body: jsonEncode(affiliation.toJson()),
      );
      return response;
    } catch (e) {
      debugPrint("Error in uploading affiliation : $e");
      return http.Response("Error in uploading affiliation : $e", 500);
    }
  }

  Future<FeedBackModel> getReviews(String doctorId) async {
    if (useDemoData) return demoFeedback;
    try {

      final http.Response response = await ApiClient.instance.get(
        Uri.parse("$doctorBaseUrl/$doctorId/feedback"),
      );
      if (response.statusCode == 200) {
        return FeedBackModel.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load reviews (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<DoctorEarningsModel> getEarnings({required String period}) async {
    if (useDemoData) return demoEarnings(period);
    try {
      final doctorId = await storage.read(key: "doctorId");
      if (doctorId == null) {
        throw "Please Sign In Again!";
      }
      final Uri url = Uri.parse(
        "$doctorBaseUrl/$doctorId/finance/earning?period=$period",
      );
      final http.Response response = await ApiClient.instance.get(url);
      if (response.statusCode == 200) {
        return DoctorEarningsModel.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw "No transactions yet!";
      } else {
        throw Exception('Failed to load earnings (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }
}
