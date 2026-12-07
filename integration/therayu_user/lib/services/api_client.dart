import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:therayu_user/services/token_manager.dart';
import 'package:therayu_user/utils/exceptions.dart';

/// One authenticated HTTP entry point: bearer token attach, uniform timeout,
/// automatic refresh-and-retry once on 401, and connectivity/timeout errors
/// mapped to [NetworkException]. Migrate services from raw `http.*` to this.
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
    if (res.statusCode == 401 && auth) {
      final ok = await TokenManager.instance.refresh();
      if (ok) res = await attempt();
    }
    return res;
  }
}
