import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/token_manager.dart';
import 'package:therayu_doctor/utils/exceptions.dart';

/// One authenticated HTTP entry point for the whole app. Every call gets:
///  • the bearer token attached (rebuilt per attempt, so retries use a fresh one)
///  • a uniform timeout (no more indefinitely-hanging requests)
///  • automatic refresh-and-retry once on 401 (seamless session continuity)
///  • connectivity/timeout errors mapped to [NetworkException]
///
/// Migrate services from raw `http.get/post` to `ApiClient.instance.get/post`.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const Duration _defaultTimeout = Duration(seconds: 20);

  Future<Map<String, String>> _headers(Map<String, String>? extra, bool auth) async {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (extra != null) h.addAll(extra);
    if (auth) {
      final t = await TokenManager.instance.accessToken();
      if (t != null) h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  Future<http.Response> get(Uri url,
          {Map<String, String>? headers, bool auth = true, Duration? timeout}) =>
      _send(() async => http.get(url, headers: await _headers(headers, auth)),
          auth: auth, timeout: timeout);

  Future<http.Response> post(Uri url,
          {Object? body,
          Map<String, String>? headers,
          bool auth = true,
          Duration? timeout}) =>
      _send(
          () async =>
              http.post(url, headers: await _headers(headers, auth), body: body),
          auth: auth,
          timeout: timeout);

  Future<http.Response> put(Uri url,
          {Object? body,
          Map<String, String>? headers,
          bool auth = true,
          Duration? timeout}) =>
      _send(
          () async =>
              http.put(url, headers: await _headers(headers, auth), body: body),
          auth: auth,
          timeout: timeout);

  Future<http.Response> patch(Uri url,
          {Object? body,
          Map<String, String>? headers,
          bool auth = true,
          Duration? timeout}) =>
      _send(
          () async =>
              http.patch(url, headers: await _headers(headers, auth), body: body),
          auth: auth,
          timeout: timeout);

  Future<http.Response> delete(Uri url,
          {Object? body,
          Map<String, String>? headers,
          bool auth = true,
          Duration? timeout}) =>
      _send(
          () async =>
              http.delete(url, headers: await _headers(headers, auth), body: body),
          auth: auth,
          timeout: timeout);

  Future<http.Response> _send(Future<http.Response> Function() call,
      {required bool auth, Duration? timeout}) async {
    final to = timeout ?? _defaultTimeout;

    Future<http.Response> attempt() async {
      try {
        return await call().timeout(to);
      } on TimeoutException {
        throw const NetworkException('The request timed out. Please try again.');
      } on SocketException {
        throw const NetworkException('No internet connection.');
      } on http.ClientException {
        throw const NetworkException('Network error. Please try again.');
      } on HandshakeException {
        throw const NetworkException('Secure connection failed. Please try again.');
      }
    }

    var res = await attempt();

    // Session continuity: refresh once on 401 and replay the request.
    if (res.statusCode == 401 && auth) {
      final ok = await TokenManager.instance.refresh();
      if (ok) {
        res = await attempt();
      }
    }
    return res;
  }
}
