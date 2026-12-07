import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/token_manager.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// Resolves the logged-in doctor's `doctorId`.
///
/// The id is normally cached in secure storage by the splash flow, but any
/// entry to the Dashboard that skips splash — a fresh login, a
/// register → complete-profile → dashboard hop, a profile update, a deep link,
/// or the web build — used to leave it null, so data services either threw
/// "Doctor not authenticated" or called the API with id `0` until a manual
/// refresh.
///
/// [ensureDoctorId] returns the cached id, or fetches it from the backend once
/// (`/admin/user/get_id`) and caches it. Single-flight: concurrent callers
/// share one network call.
class SessionService {
  SessionService._();
  static final SessionService instance = SessionService._();

  static const _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 15);

  Future<int?>? _inFlight;

  /// Cached id if valid, else a freshly-fetched-and-cached id, else null.
  Future<int?> ensureDoctorId() async {
    final cached = int.tryParse(await _storage.read(key: 'doctorId') ?? '');
    if (cached != null && cached > 0) return cached;
    return _inFlight ??= _fetch().whenComplete(() => _inFlight = null);
  }

  Future<int?> _fetch() async {
    try {
      // A cold start with a lapsed token would otherwise fail get_id with 401.
      await TokenManager.instance.refreshIfNeeded();
      final token = await _storage.read(key: 'accessToken');
      if (token == null) return null;
      final res = await http.get(
        Uri.parse('$adminServerIP/admin/user/get_id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);
      if (res.statusCode == 200) {
        final id = int.tryParse(res.body.trim());
        if (id != null && id > 0) {
          await _storage.write(key: 'doctorId', value: '$id');
          return id;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
