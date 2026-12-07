import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/exercise/exercise_model.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/meditation_model.dart';
import 'package:therayu_doctor/services/api_client.dart';
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';
import 'package:therayu_doctor/utils/demo_data.dart';

class ExerciseService {
  static final String _exerciseBase = '$doctorServerIP/api/exercise';
  static final String _libraryBase = '$doctorServerIP/api/exercises';

  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 10);

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<int?> _doctorId() async {
    final id = int.tryParse(await _storage.read(key: 'doctorId') ?? '');
    if (id != null && id > 0) return id;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    return SessionService.instance.ensureDoctorId();
  }

  /// [mine] = true returns only the exercises this doctor created.
  Future<List<ExerciseModel>> fetchExercises({bool mine = false}) async {
    if (useDemoData) return demoExercises;
    var uri = Uri.parse('$_exerciseBase/list');
    if (mine) {
      final drId = await _doctorId();
      if (drId != null) {
        uri = uri.replace(queryParameters: {'createdBy': '$drId'});
      }
    }
    final response = await ApiClient.instance.get(uri);
    debugPrint('fetchExercises: ${response.statusCode}');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ExerciseModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load exercises: ${response.statusCode}');
  }

  Future<void> createExercise({
    required String name,
    String? conditions,
    String? description,
    int? duration,
    int? reps,
    String? discipline,
  }) async {
    final drId = await _doctorId();
    final body = jsonEncode({
      'name': name,
      if (conditions != null && conditions.isNotEmpty) 'conditions': conditions,
      if (description != null && description.isNotEmpty) 'description': description,
      if (duration != null) 'duration': duration,
      if (reps != null) 'reps': reps,
      if (discipline != null && discipline.isNotEmpty) 'discipline': discipline,
      if (drId != null) 'createdByDoctorId': drId,
    });
    final response =
        await ApiClient.instance.post(Uri.parse(_exerciseBase), body: body);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create exercise: ${response.statusCode}');
    }
  }

  Future<ExerciseModel> fetchExerciseById(int id) async {
    final response =
        await ApiClient.instance.get(Uri.parse('$_exerciseBase/$id'));
    if (response.statusCode == 200) {
      return ExerciseModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load exercise $id: ${response.statusCode}');
  }

  Future<List<MeditationModel>> fetchMeditations() async {
    if (useDemoData) return demoMeditations;
    final response = await ApiClient.instance
        .get(Uri.parse('$_libraryBase/get-meditations'));
    debugPrint('fetchMeditations: ${response.statusCode}');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => MeditationModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load meditations: ${response.statusCode}');
  }

  Future<void> createMeditation({
    required String name,
    required String type,
    String? category,
    String? level,
    String? description,
    String? steps,
    int? durationWeeks,
    String? frequency,
    String? contraindications,
    String? notes,
  }) async {
    final body = jsonEncode({
      'name': name,
      'type': type,
      if (category != null && category.isNotEmpty) 'category': category,
      if (level != null && level.isNotEmpty) 'level': level,
      if (description != null && description.isNotEmpty) 'description': description,
      if (steps != null && steps.isNotEmpty) 'steps': steps,
      if (durationWeeks != null) 'durationWeeks': durationWeeks,
      if (frequency != null && frequency.isNotEmpty) 'frequency': frequency,
      if (contraindications != null && contraindications.isNotEmpty) 'contraindications': contraindications,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    final response = await ApiClient.instance
        .post(Uri.parse('$_libraryBase/create-meditation'), body: body);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create meditation: ${response.statusCode}');
    }
  }

  Future<List<MeditationModel>> searchMeditations({
    String? q,
    String? type,
    String? level,
    String? category,
    int page = 0,
    int size = 50,
  }) async {
    final uri = Uri.parse('$_libraryBase/search').replace(
      queryParameters: {
        if (q != null && q.isNotEmpty) 'q': q,
        if (type != null && type.isNotEmpty) 'type': type,
        if (level != null && level.isNotEmpty) 'level': level,
        if (category != null && category.isNotEmpty) 'category': category,
        'page': page.toString(),
        'size': size.toString(),
      },
    );
    final response = await http
        .get(uri, headers: await _headers())
        .timeout(_timeout);
    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> content = body['content'] ?? [];
      return content.map((e) => MeditationModel.fromJson(e)).toList();
    }
    throw Exception('Failed to search meditations: ${response.statusCode}');
  }
}
