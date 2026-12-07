import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/medical_history_model.dart';
import 'package:therayu_doctor/doctor_app/models/progress_model.dart';
import 'package:therayu_doctor/doctor_app/models/schedule_model.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/utils/demo_data.dart';

class UserApiService {
  static final String _base = '$userServerIP/api/user';

  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 15);

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<MedicalHistoryModel?> fetchMedicalHistory(int userId) async {
    if (useDemoData) return demoMedicalHistory;
    final url = '$_base/$userId/medical-history';
    debugPrint('fetchMedicalHistory: $url');
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return MedicalHistoryModel.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      debugPrint('fetchMedicalHistory error: $e');
    }
    return null;
  }

  /// Treatment goals for a patient, newest first.
  Future<List<Map<String, dynamic>>> fetchGoals(int userId) async {
    final url = '$_base/$userId/goals';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchGoals error: $e');
    }
    return [];
  }

  /// Create a measurable goal for the patient. Returns true on success.
  Future<bool> addGoal(int userId, Map<String, dynamic> body) async {
    final url = '$_base/$userId/goals';
    try {
      final response = await http
          .post(Uri.parse(url),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('addGoal error: $e');
      return false;
    }
  }

  /// Update a goal (current value / status). Returns true on success.
  Future<bool> updateGoal(
      int userId, int goalId, Map<String, dynamic> body) async {
    final url = '$_base/$userId/goals/$goalId';
    try {
      final response = await http
          .patch(Uri.parse(url),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('updateGoal error: $e');
      return false;
    }
  }

  /// Meditations the doctor assigned to this patient's treatment plan.
  Future<List<Map<String, dynamic>>> fetchMeditations(int userId) async {
    final url = '$_base/$userId/meditations';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchMeditations error: $e');
    }
    return [];
  }

  /// Standardised outcome scores for a patient, oldest first (for trending).
  Future<List<Map<String, dynamic>>> fetchOutcomeScores(int userId) async {
    final url = '$_base/$userId/outcome-scores';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchOutcomeScores error: $e');
    }
    return [];
  }

  /// Record an outcome score. Returns true on success.
  Future<bool> addOutcomeScore(int userId, Map<String, dynamic> body) async {
    final url = '$_base/$userId/outcome-scores';
    try {
      final response = await http
          .post(Uri.parse(url),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('addOutcomeScore error: $e');
      return false;
    }
  }

  /// Offer a freed slot to a specific waitlisted patient (notifies them).
  Future<bool> offerWaitlistSlot(int waitlistId) async {
    final url = '$_base/waitlist/$waitlistId/offer';
    try {
      final response = await http
          .post(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('offerWaitlistSlot error: $e');
      return false;
    }
  }

  /// Patients on this doctor's waitlist.
  Future<List<Map<String, dynamic>>> fetchDoctorWaitlist(int doctorId) async {
    final url = '$_base/waitlist/doctor/$doctorId';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchDoctorWaitlist error: $e');
    }
    return [];
  }

  /// Body pain marks for a patient, oldest first (for trending).
  Future<List<Map<String, dynamic>>> fetchBodyPain(int userId) async {
    final url = '$_base/$userId/body-pain';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchBodyPain error: $e');
    }
    return [];
  }

  /// Mark pain on a body region. Returns true on success.
  Future<bool> addBodyPain(int userId, Map<String, dynamic> body) async {
    final url = '$_base/$userId/body-pain';
    try {
      final response = await http
          .post(Uri.parse(url),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('addBodyPain error: $e');
      return false;
    }
  }

  /// SOAP progress notes for a patient, newest first.
  Future<List<Map<String, dynamic>>> fetchSoapNotes(int userId) async {
    final url = '$_base/$userId/soap-notes';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchSoapNotes error: $e');
    }
    return [];
  }

  /// Save a SOAP progress note. Returns true on success.
  Future<bool> addSoapNote(int userId, Map<String, dynamic> body) async {
    final url = '$_base/$userId/soap-notes';
    try {
      final response = await http
          .post(Uri.parse(url),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('addSoapNote error: $e');
      return false;
    }
  }

  /// Whether the patient has a treatment consent on file (latest agreed).
  Future<Map<String, dynamic>?> fetchLatestConsent(int userId) async {
    final url = '$_base/$userId/consent';
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final list = (jsonDecode(response.body) as List<dynamic>)
            .cast<Map<String, dynamic>>();
        for (final c in list) {
          if (c['agreed'] == true) return c;
        }
      }
    } catch (e) {
      debugPrint('fetchLatestConsent error: $e');
    }
    return null;
  }

  /// Patient between-visit check-ins (symptom + post-exercise), newest first.
  Future<List<Map<String, dynamic>>> fetchCheckins(int userId) async {
    final url = '$_base/$userId/checkins';
    debugPrint('fetchCheckins: $url');
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('fetchCheckins error: $e');
    }
    return [];
  }

  Future<ProgressModel?> fetchProgress(int userId) async {
    if (useDemoData) return demoProgress;
    final url = '$_base/$userId/progress';
    debugPrint('fetchProgress: $url');
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return ProgressModel.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      debugPrint('fetchProgress error: $e');
    }
    return null;
  }

  Future<List<ScheduleModel>> fetchSchedule(int userId) async {
    if (useDemoData) return demoSchedule(userId);
    final url = '$_base/$userId/schedule';
    debugPrint('fetchSchedule: $url');
    try {
      final response = await http
          .get(Uri.parse(url), headers: await _headers())
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((e) => ScheduleModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('fetchSchedule error: $e');
    }
    return [];
  }
}
