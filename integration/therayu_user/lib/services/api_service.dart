import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/city_model.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/services/file_pick.dart';
import 'package:therayu_user/utils/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiService {
  final FlutterSecureStorage storage = FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 20);

  /// Injectable HTTP client — defaults to a real client in production,
  /// overridable with a MockClient in tests.
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  //helpers

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get headers with authorization
  Future<Map<String, String>> headersWithToken() async {
    final token = await storage.read(key: "accessToken") ?? '';
    debugPrint('headersWithToken: token=${token.isEmpty ? 'EMPTY' : 'present'}');
    return {..._headers, 'Authorization': 'Bearer $token'};
  }

  /// The logged-in patient's profile user.id, or null if not resolved yet.
  Future<int?> currentUserId() async {
    final raw = await storage.read(key: 'userId');
    final id = int.tryParse(raw ?? '');
    if (id != null && id > 0) return id;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    return SessionService.instance.ensureUserId();
  }

  /// Register this device's FCM token so the backend can push notifications
  /// (appointments, messages, documents) even when the app is closed.
  Future<void> registerDeviceToken(String token) async {
    final raw = await storage.read(key: 'userId');
    final userId = int.tryParse(raw ?? '');
    if (userId == null) return; // not logged in yet
    await _client
        .put(
          Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/fcm-token'),
          headers: await headersWithToken(),
          body: jsonEncode({'fcmToken': token}),
        )
        .timeout(_timeout);
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      debugPrint(
        "${response.statusCode.toString()} : ${response.body.toString()}",
      );
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      String errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        errorMessage =
            errorBody['message'] ?? errorBody['error'] ?? 'Unknown error';
      } catch (_) {
        errorMessage = response.body.isNotEmpty
            ? response.body
            : 'Unknown error';
      }
      throw ApiException(errorMessage, response.statusCode);
    }
  }

  // ========== API ENDPOINTS ==========

  /// Create a new patient profile
  Future<http.Response> createPatientProfile(
    UserProfileData profileData,
  ) async {
    try {
      debugPrint("Profile data = \n \t${profileData.toString()}");
      final response = await _client
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/create-profile'),
            headers: await headersWithToken(),
            body: jsonEncode(profileData.toJson()),
          )
          .timeout(_timeout);
      debugPrint(
        "response from create patient profile ${response.statusCode} , ${response.body}",
      );

      return response;
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// PATCH update an existing patient profile
  Future<http.Response> patchUserProfile(
    int userId,
    UserProfileData profileData,
  ) async {
    try {
      final response = await _client
          .patch(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/profile'),
            headers: await headersWithToken(),
            body: jsonEncode(profileData.toJson()),
          )
          .timeout(_timeout);
      debugPrint('patchUserProfile ${response.statusCode} ${response.body}');
      return response;
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Update existing patient profile
  Future<Map<String, dynamic>> updatePatientProfile(
    int userId,
    UserProfileData profileData,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse(
              '${AppConstant.baseUserUrl}/api/user/patient-profile/$userId',
            ),
            headers: _headers,
            body: jsonEncode(profileData.toJson()),
          )
          .timeout(_timeout);

      return await _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Get user profile by ID
  Future<Map<String, dynamic>> getUserProfile(int userId) async {
    try {
      final response = await _client
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);

      return await _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  Future<List<Map<String, dynamic>>> _handleListResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return [];
      debugPrint("${response.statusCode} : ${response.body}");
      final decoded = jsonDecode(response.body);
      if (decoded is List) return decoded.cast<Map<String, dynamic>>();
      return [];
    } else {
      String errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        errorMessage = errorBody['message'] ?? errorBody['error'] ?? 'Unknown error';
      } catch (_) {
        errorMessage = response.body.isNotEmpty ? response.body : 'Unknown error';
      }
      throw ApiException(errorMessage, response.statusCode);
    }
  }

  /// Get list of diagnoses for a user
  Future<List<Map<String, dynamic>>> getDiagnosis(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/diagnosis'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Log a patient check-in. [type] is 'SYMPTOM' or 'POST_EXERCISE'.
  Future<void> addCheckin(
    int userId, {
    required String type,
    int? painLevel,
    String? feeling,
    String? note,
    int? exerciseId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/checkin'),
            headers: await headersWithToken(),
            body: jsonEncode({
              'type': type,
              if (painLevel != null) 'painLevel': painLevel,
              if (feeling != null) 'feeling': feeling,
              if (note != null && note.isNotEmpty) 'note': note,
              if (exerciseId != null) 'exerciseId': exerciseId,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException('Failed to save check-in', response.statusCode);
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Join a doctor's waitlist — notified in-app when a slot frees up.
  Future<void> joinWaitlist(int userId, int doctorId, {String? note}) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/waitlist'),
            headers: await headersWithToken(),
            body: jsonEncode({
              'doctorId': doctorId,
              if (note != null) 'note': note,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException('Failed to join waitlist', response.statusCode);
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Record patient consent (e.g. to treatment).
  Future<void> addConsent(
    int userId, {
    String consentType = 'TREATMENT',
    required bool agreed,
    String? signatureName,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/consent'),
            headers: await headersWithToken(),
            body: jsonEncode({
              'consentType': consentType,
              'agreed': agreed,
              if (signatureName != null) 'signatureName': signatureName,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException('Failed to save consent', response.statusCode);
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Consent records for a patient, newest first.
  Future<List<Map<String, dynamic>>> getConsents(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/consent'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Treatment goals the doctor set for this patient, newest first.
  Future<List<Map<String, dynamic>>> getGoals(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/goals'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// All check-ins for a patient, newest first.
  Future<List<Map<String, dynamic>>> getCheckins(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/checkins'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Get user progress (physiotherapy + yoga)
  Future<Map<String, dynamic>> getUserProgress(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/progress'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// CR12: Progress Update — visit-over-visit deltas from progressive
  /// assessments (pain, mobility, ROM, focus, improvement, functional activity)
  /// plus a pain series for the chart. Returns {} if none / on error, so the
  /// existing yoga-based progress still renders.
  Future<Map<String, dynamic>> getProgressUpdate(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/progress-update'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return await _handleResponse(response);
      }
      return {};
    } catch (_) {
      return {};
    }
  }

  /// CR12: the patient's treatment plan for the Medical Details tab. Returns
  /// {} if none / on error so the tab shows its empty state gracefully.
  Future<Map<String, dynamic>> getTreatmentPlan(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/treatment-plan'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      if (response.statusCode == 200 && response.body.isNotEmpty &&
          response.body != 'null') {
        return await _handleResponse(response);
      }
      return {};
    } catch (_) {
      return {};
    }
  }

  /// Get medical history for a user
  Future<Map<String, dynamic>> getMedicalHistory(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/medical-history'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// POST a patient self-reported progress log entry
  /// Toggle whether the patient has completed an assigned exercise for their
  /// current plan. Returns the updated {completed, exerciseDone, exerciseAllotted}.
  Future<Map<String, dynamic>> toggleExerciseDone(
      int userId, int exerciseId) async {
    try {
      final response = await http
          .post(
            Uri.parse(
                '${AppConstant.baseUserUrl}/api/user/$userId/treatment-plan/exercise/$exerciseId/toggle'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('Failed to update exercise (${response.statusCode})');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  Future<void> postProgressLog(
    int userId, {
    required int painLevel,
    String? mobility,
    String? notes,
  }) async {
    final body = <String, dynamic>{
      'painLevel': painLevel,
      if (mobility != null && mobility.isNotEmpty) 'mobility': mobility,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/progress-log'),
            headers: await headersWithToken(),
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('Failed to log progress (${response.statusCode})');
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Get reports for a user (diagnostic + clinical)
  Future<List<Map<String, dynamic>>> getReports(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/reports'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Patient uploads their own report (e.g. a lab report) with a description.
  /// Separate from doctor-patient document sharing — these are the patient's
  /// own records, filed under a category (LAB / IMAGING).
  Future<Map<String, dynamic>> uploadReport({
    required int userId,
    required PickedUpload file,
    String? reportName,
    String category = 'LAB',
    String? type,
  }) async {
    final uri = Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/reports');
    final req = http.MultipartRequest('POST', uri)
      ..files.add(await file.toMultipartFile('file'))
      ..fields['category'] = category;
    if (reportName != null && reportName.isNotEmpty) {
      req.fields['reportName'] = reportName;
    }
    if (type != null && type.isNotEmpty) req.fields['type'] = type;
    final token = await storage.read(key: 'accessToken');
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }

    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw ApiException('Failed to upload report (${res.statusCode})');
  }

  /// Search cities by name (used for city picker in profile creation)
  Future<List<CityModel>> getCities(String query) async {
    try {
      final uri = Uri.parse('${AppConstant.baseUserUrl}/api/user/cities')
          .replace(queryParameters: {'query': query});
      final response = await _client.get(uri, headers: await headersWithToken()).timeout(_timeout);
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((e) => CityModel.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Get community feed posts (latest 50)
  Future<List<Map<String, dynamic>>> getCommunityPosts() async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/community/posts'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Create a community post
  Future<void> createCommunityPost(int userId, String content) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/community/posts'),
            headers: await headersWithToken(),
            body: jsonEncode({'content': content}),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('Failed to create post (${response.statusCode})');
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Get chat messages for an appointment
  Future<List<Map<String, dynamic>>> getMessages(int userId, int appointmentId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/appointment/$appointmentId/messages'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Send a chat message for an appointment
  Future<void> sendMessage(int userId, int appointmentId, String content) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/appointment/$appointmentId/messages'),
            headers: await headersWithToken(),
            body: jsonEncode({'content': content}),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('Failed to send message (${response.statusCode})');
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Get in-app notifications for a user
  Future<List<Map<String, dynamic>>> getNotifications(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/notifications'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Mark a notification as read
  Future<void> markNotificationRead(int userId, int notifId) async {
    try {
      final response = await http
          .patch(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/notifications/$notifId/read'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('Failed to mark notification as read (${response.statusCode})');
      }
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Fetch all assessments for the patient
  Future<List<Map<String, dynamic>>> getAssessments(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/assessments'),
            headers: await headersWithToken(),
          )
          .timeout(_timeout);
      return await _handleListResponse(response);
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw ApiException('Failed to connect to server. Please try again.');
    }
  }

  /// Health check endpoint (optional - for testing connectivity)
  Future<bool> checkConnection() async {
    try {
      final response = await http
          .get(Uri.parse('${AppConstant.baseUserUrl}/api/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
