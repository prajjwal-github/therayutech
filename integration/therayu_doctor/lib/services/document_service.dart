import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/shared_document.dart';
import 'package:therayu_doctor/services/file_pick.dart';
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// Document sharing for the doctor app: share a file with a patient or another
/// doctor, list documents, and resolve a fresh download URL.
class DocumentService {
  static final String _base = '$doctorServerIP/api/doctor';
  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 40);

  /// File uploads need far longer than the 40s used for small JSON calls: a
  /// large document on a slow connection would otherwise throw a
  /// TimeoutException and show "Could not share document" even though
  /// .timeout() can't cancel the request, so the upload still succeeds
  /// server-side moments later.
  final _uploadTimeout = const Duration(minutes: 5);

  Future<int> _drId() async {
    final s = await _storage.read(key: 'doctorId') ?? '0';
    var id = int.tryParse(s) ?? 0;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id <= 0) id = await SessionService.instance.ensureDoctorId() ?? 0;
    return id;
  }

  Future<String?> _token() => _storage.read(key: 'accessToken');

  /// Upload + share a document. [recipientRole] is 'PATIENT' or 'DOCTOR'.
  Future<SharedDocument> shareDocument({
    required PickedUpload file,
    required int recipientId,
    String recipientRole = 'PATIENT',
    int? appointmentId,
    String? note,
  }) async {
    final drId = await _drId();
    final token = await _token();
    final uri = Uri.parse('$_base/$drId/documents');
    final req = http.MultipartRequest('POST', uri)
      ..fields['recipientId'] = recipientId.toString()
      ..fields['recipientRole'] = recipientRole
      ..files.add(await file.toMultipartFile('file'));
    if (appointmentId != null) req.fields['appointmentId'] = appointmentId.toString();
    if (note != null && note.isNotEmpty) req.fields['note'] = note;
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    final streamed = await req.send().timeout(_uploadTimeout);
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return SharedDocument.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    debugPrint('shareDocument failed ${res.statusCode}: ${res.body}');
    throw Exception('Failed to share document (${res.statusCode})');
  }

  /// Ask the patient to upload a document (no file). [note] describes what's
  /// needed. Creates a request the patient sees + gets notified about.
  Future<SharedDocument> requestDocument({
    required int recipientId,
    int? appointmentId,
    String? note,
  }) async {
    final drId = await _drId();
    final token = await _token();
    final params = <String, String>{'recipientId': recipientId.toString()};
    if (appointmentId != null) params['appointmentId'] = appointmentId.toString();
    if (note != null && note.isNotEmpty) params['note'] = note;
    final uri = Uri.parse('$_base/$drId/documents/request')
        .replace(queryParameters: params);
    final res = await http.post(
      uri,
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    ).timeout(_timeout);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return SharedDocument.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    debugPrint('requestDocument failed ${res.statusCode}: ${res.body}');
    throw Exception('Failed to request document (${res.statusCode})');
  }

  Future<List<SharedDocument>> getDocuments() async {
    final drId = await _drId();
    final token = await _token();
    final res = await http.get(
      Uri.parse('$_base/$drId/documents'),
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
