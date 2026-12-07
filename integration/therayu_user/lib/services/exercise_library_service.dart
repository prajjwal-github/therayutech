import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/exercise/assigned_exercise_model.dart';
import 'package:therayu_user/models/exercise/assigned_meditation_model.dart';
import 'package:therayu_user/models/exercise/exercise_library_model.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';

class ExerciseLibraryService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 15);

  Future<Map<String, String>> _authHeaders() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Resolve the patient id, self-healing (fetch + cache) when it isn't stored
  /// yet — otherwise these URLs became `/api/user/null/...` and 404'd.
  Future<int> _userId() async {
    final raw = await _storage.read(key: 'userId');
    var id = int.tryParse(raw ?? '');
    if (id == null || id <= 0) id = await SessionService.instance.ensureUserId();
    if (id == null || id <= 0) throw Exception('User not authenticated');
    return id;
  }

  /// CR10: meditations assigned by the patient's doctor.
  /// Served by the user backend (not the doctor exercise API) because
  /// meditations live in the `library` table and are linked per treatment plan.
  Future<List<AssignedMeditationModel>> getAssignedMeditations() async {
    final userId = await _userId();
    final uri = Uri.parse(
        '${AppConstant.baseUserUrl}/api/user/$userId/meditations');
    final res = await http
        .get(uri, headers: await _authHeaders())
        .timeout(_timeout);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list
          .map((e) =>
              AssignedMeditationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load meditations (${res.statusCode})');
  }

  /// Exercises the patient's doctor prescribed (treatment plan).
  Future<List<AssignedExerciseModel>> getAssignedExercises() async {
    final userId = await _userId();
    final uri = Uri.parse(
        '${AppConstant.baseUserUrl}/api/user/$userId/exercises');
    final res = await http
        .get(uri, headers: await _authHeaders())
        .timeout(_timeout);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list
          .map((e) =>
              AssignedExerciseModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load exercises (${res.statusCode})');
  }

  /// Mark a prescribed exercise done / not-done. Returns the new done state.
  Future<bool> toggleExerciseDone(int exerciseId) async {
    final userId = await _userId();
    final uri = Uri.parse(
        '${AppConstant.baseUserUrl}/api/user/$userId/treatment-plan/exercise/$exerciseId/toggle');
    final res = await http
        .post(uri, headers: await _authHeaders())
        .timeout(_timeout);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      if (body is Map && body['completed'] != null) {
        return body['completed'] == true;
      }
      return true;
    }
    throw Exception('Failed to update exercise (${res.statusCode})');
  }

  /// Library exercises recommended for the patient's condition.
  /// Matches the library against keywords from the patient's diagnosis;
  /// falls back to beginner-level exercises (then the first few) so the tab
  /// is never empty. Recommendations are informational — not doctor-prescribed.
  Future<List<ExerciseLibraryModel>> getRecommendedExercises() async {
    final all = await getExercises();
    if (all.isEmpty) return const [];

    final keywords = await _conditionKeywords();
    if (keywords.isNotEmpty) {
      final matched = all.where((e) {
        final hay = [
          e.category ?? '',
          e.name,
          e.description ?? '',
          e.type ?? '',
        ].join(' ').toLowerCase();
        return keywords.any((k) => hay.contains(k));
      }).toList();
      if (matched.isNotEmpty) return matched;
    }

    // Fallback: beginner-friendly exercises, else the first handful.
    final beginner = all
        .where((e) => (e.level ?? '').toLowerCase().contains('beg'))
        .toList();
    if (beginner.isNotEmpty) return beginner;
    return all.take(6).toList();
  }

  /// Lower-cased keyword set drawn from the patient's diagnosis text
  /// (diagnosis / affected area / condition). Returns [] on any failure.
  Future<Set<String>> _conditionKeywords() async {
    try {
      final userId = await _userId();
      final uri = Uri.parse(
          '${AppConstant.baseUserUrl}/api/user/$userId/diagnosis');
      final res = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);
      if (res.statusCode != 200) return {};
      final decoded = jsonDecode(res.body);
      final list = decoded is List ? decoded : const [];
      final words = <String>{};
      for (final item in list) {
        if (item is! Map) continue;
        for (final key in const [
          'diagnosis',
          'affectedArea',
          'affected_area',
          'condition',
          'bodyPart',
          'chiefComplaint'
        ]) {
          final v = item[key];
          if (v is String && v.trim().isNotEmpty) {
            for (final w in v.toLowerCase().split(RegExp(r'[^a-z]+'))) {
              if (w.length >= 4) words.add(w);
            }
          }
        }
      }
      return words;
    } catch (_) {
      return {};
    }
  }

  Future<List<ExerciseLibraryModel>> getExercises() async {
    try {
      final uri = Uri.parse(
        '${AppConstant.baseDoctorUrl}/api/exercise/list',
      );
      final response = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);

      debugPrint('Exercises: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> list = body is List ? body : [];
        return list
            .map((e) =>
                ExerciseLibraryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load exercises: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches all exercises and filters client-side (no server-side search endpoint).
  Future<List<ExerciseLibraryModel>> searchExercises({
    required String query,
    String? type,
    String? level,
    String? category,
  }) async {
    final all = await getExercises();
    final q = query.toLowerCase();
    return all.where((e) {
      final matchesQuery = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          (e.description?.toLowerCase().contains(q) ?? false);
      final matchesType = type == null || e.type == type;
      final matchesLevel = level == null || e.level == level;
      final matchesCategory = category == null || e.category == category;
      return matchesQuery && matchesType && matchesLevel && matchesCategory;
    }).toList();
  }

  Future<ExerciseLibraryModel> getExerciseDetail(int id) async {
    try {
      final uri =
          Uri.parse('${AppConstant.baseDoctorUrl}/api/exercise/$id');
      final response = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return ExerciseLibraryModel.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
