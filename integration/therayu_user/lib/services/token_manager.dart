import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/error_reporter.dart';

/// Context-free token store + refresh (single-flight). Callable from the HTTP
/// layer and lifecycle resume without a BuildContext.
class TokenManager {
  TokenManager._();
  static final TokenManager instance = TokenManager._();

  static const _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 15);
  static const _earlyWindow = Duration(seconds: 60);

  Future<String?> accessToken() => _storage.read(key: 'accessToken');
  Future<String?> refreshTokenValue() => _storage.read(key: 'refreshToken');

  Future<bool> hasSession() async => (await refreshTokenValue()) != null;

  Future<bool> isExpired() async {
    final iso = await _storage.read(key: 'expiresIn');
    final exp = iso == null ? null : DateTime.tryParse(iso);
    if (exp == null) return false;
    return DateTime.now().isAfter(exp.subtract(_earlyWindow));
  }

  Future<void> clear() => _storage.deleteAll();

  Future<void> _persist(Map<String, dynamic> body) async {
    if (body['accessToken'] != null) {
      await _storage.write(key: 'accessToken', value: '${body['accessToken']}');
    }
    if (body['refreshToken'] != null) {
      await _storage.write(key: 'refreshToken', value: '${body['refreshToken']}');
    }
    final exp = body['expiresIn'];
    if (exp is int) {
      await _storage.write(
        key: 'expiresIn',
        value: DateTime.now().add(Duration(seconds: exp)).toIso8601String(),
      );
    }
  }

  Future<bool>? _inFlight;

  Future<bool> refresh() => _inFlight ??=
      _doRefresh().whenComplete(() => _inFlight = null);

  Future<bool> _doRefresh() async {
    try {
      final rt = await refreshTokenValue();
      if (rt == null) return false;
      final res = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/refresh'),
            headers: const {'Content-Type': 'application/json'},
            body: json.encode({'refreshToken': rt}),
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        await _persist(json.decode(res.body) as Map<String, dynamic>);
        return true;
      }
      if (res.statusCode == 400 || res.statusCode == 401) {
        await clear();
      }
      return false;
    } catch (e, s) {
      ErrorReporter.report(e, s, context: 'token-refresh');
      return false;
    }
  }

  Future<void> refreshIfNeeded() async {
    if (await hasSession() && await isExpired()) {
      await refresh();
    }
  }
}
