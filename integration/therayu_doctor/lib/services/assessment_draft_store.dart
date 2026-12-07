import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// On-device autosave for in-progress medical assessments.
///
/// A draft is kept purely locally while the doctor fills the multi-step form.
/// It is written on every change (debounced), offered back on the next open of
/// the same assessment, and cleared once the assessment is submitted (or when
/// the server is found to already hold a completed assessment). Because drafts
/// never leave the device, the backend only ever sees *completed* assessments —
/// so patient reports/summaries show an assessment only once it is finished.
class AssessmentDraftStore {
  AssessmentDraftStore._();
  static final AssessmentDraftStore instance = AssessmentDraftStore._();

  static const _prefix = 'assessment_draft::';
  final _storage = const FlutterSecureStorage();

  // Coalesce rapid edits into a single write per key.
  final Map<String, Timer> _debounce = {};

  /// Key is anchored to the appointment when there is one (assessments are
  /// normally tied to an appointment); otherwise it falls back to the patient.
  /// Submit only knows the appointmentId, so the same anchor must be used here.
  String _key(String type, int appointmentId, int patientId) {
    final anchor = appointmentId > 0 ? 'a$appointmentId' : 'p$patientId';
    return '$_prefix$type::$anchor';
  }

  /// Persist the current form [data] and [step], debounced.
  void saveDebounced(
    String type,
    int appointmentId,
    int patientId, {
    required int step,
    required Map<String, dynamic> data,
  }) {
    final key = _key(type, appointmentId, patientId);
    _debounce[key]?.cancel();
    _debounce[key] = Timer(const Duration(milliseconds: 600), () {
      _write(key, step, data);
    });
  }

  Future<void> _write(String key, int step, Map<String, dynamic> data) async {
    try {
      final payload = jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'step': step,
        'data': data,
      });
      await _storage.write(key: key, value: payload);
    } catch (e) {
      debugPrint('AssessmentDraftStore write failed: $e');
    }
  }

  /// Returns the stored draft (`{savedAt, step, data}`) or null.
  Future<Map<String, dynamic>?> load(
      String type, int appointmentId, int patientId) async {
    try {
      final raw = await _storage.read(key: _key(type, appointmentId, patientId));
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      return map is Map<String, dynamic> ? map : null;
    } catch (e) {
      debugPrint('AssessmentDraftStore load failed: $e');
      return null;
    }
  }

  Future<bool> exists(String type, int appointmentId, int patientId) async =>
      (await load(type, appointmentId, patientId)) != null;

  /// Remove the draft (after submit, or when discarded / superseded by the
  /// server's completed assessment). Cancels any pending debounced write.
  Future<void> clear(String type, int appointmentId, int patientId) async {
    final key = _key(type, appointmentId, patientId);
    _debounce.remove(key)?.cancel();
    try {
      await _storage.delete(key: key);
    } catch (e) {
      debugPrint('AssessmentDraftStore clear failed: $e');
    }
  }

  /// Human-friendly "how long ago" for the resume prompt.
  static String savedAgo(String? iso) {
    if (iso == null) return '';
    final t = DateTime.tryParse(iso);
    if (t == null) return '';
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} hr ago';
    return '${d.inDays} day${d.inDays == 1 ? '' : 's'} ago';
  }
}
