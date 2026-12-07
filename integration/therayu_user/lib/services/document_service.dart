import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/shared_document.dart';
import 'package:therayu_user/services/file_pick.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';

/// Document sharing for the patient app: share a file with a doctor, list
/// documents, and resolve a fresh download URL.
class DocumentService {
  static final String _base = '${AppConstant.baseUserUrl}/api/user';
  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 40);

  /// File uploads need far longer than the 40s used for small JSON calls: a
  /// large document on a slow connection would otherwise throw a
  /// TimeoutException and show "Could not share document" even though
  /// .timeout() can't cancel the request, so the upload still succeeds
  /// server-side moments later.
  final _uploadTimeout = const Duration(minutes: 5);

  Future<int> _userId() async {
    final s = await _storage.read(key: 'userId') ?? '0';
    var id = int.tryParse(s.trim()) ?? 0;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id <= 0) id = await SessionService.instance.ensureUserId() ?? 0;
    return id;
  }

  Future<String?> _token() => _storage.read(key: 'accessToken');

  /// Upload + share a document with a doctor. Provide [doctorId] directly, or an
  /// [appointmentId] from which the backend resolves the doctor.
  Future<SharedDocument> shareWithDoctor({
    required PickedUpload file,
    int? doctorId,
    int? appointmentId,
    String? note,
  }) async {
    final userId = await _userId();
    final token = await _token();
    final uri = Uri.parse('$_base/$userId/documents');
    final req = http.MultipartRequest('POST', uri)
      ..files.add(await file.toMultipartFile('file'));
    if (doctorId != null) req.fields['doctorId'] = doctorId.toString();
    if (appointmentId != null) req.fields['appointmentId'] = appointmentId.toString();
    if (note != null && note.isNotEmpty) req.fields['note'] = note;
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    final streamed = await req.send().timeout(_uploadTimeout);
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return SharedDocument.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    debugPrint('shareWithDoctor failed ${res.statusCode}: ${res.body}');
    throw Exception('Failed to share document (${res.statusCode})');
  }

  Future<List<SharedDocument>> getDocuments() async {
    final userId = await _userId();
    final token = await _token();
    final res = await http.get(
      Uri.parse('$_base/$userId/documents'),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    ).timeout(_timeout);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list
          .map((e) => SharedDocument.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load documents (${res.statusCode})');
  }

  Future<List<SharedDocument>> getDocumentsForAppointment(int appointmentId) async {
    final token = await _token();
    final res = await http.get(
      Uri.parse('$_base/appointments/$appointmentId/documents'),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    ).timeout(_timeout);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list
          .map((e) => SharedDocument.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load documents (${res.statusCode})');
  }

  Future<String> getDownloadUrl(int id) async {
    final token = await _token();
    final res = await http.get(
      Uri.parse('$_base/documents/$id/url'),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    ).timeout(_timeout);
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as Map<String, dynamic>)['url'] as String;
    }
    throw Exception('Failed to get download url (${res.statusCode})');
  }
}
