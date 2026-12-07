import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/home_model.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/services/token_manager.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';

class HomeService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 30);

  Future<int> _getUserId() async {
    final raw = await _storage.read(key: 'userId');
    var id = int.tryParse(raw ?? '');
    // Self-heal: fetch + cache the id when it isn't stored yet (fresh login,
    // register → create-profile → home, profile update, deep link, web) rather
    // than hard-failing the home load until a manual refresh.
    if (id == null || id <= 0) id = await SessionService.instance.ensureUserId();
    if (id == null || id <= 0) throw Exception('User not authenticated');
    return id;
  }

  Future<Map<String, String>> _headersWithToken() async {
    final expiresIn = await _storage.read(key: 'expiresIn');
    if (expiresIn == null ||
        DateTime.tryParse(expiresIn)
                ?.isBefore(DateTime.now().add(const Duration(minutes: 1))) !=
            false) {
      throw const UnauthorizedException();
    }
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<HomeModel> getHomeData() async {
    try {
      // Refresh a stale/near-expiry access token before building headers so a
      // cold start with a lapsed token doesn't hard-fail with "could not load
      // data". No-op when the token is still valid or there's no session.
      await TokenManager.instance.refreshIfNeeded();
      final userId = await _getUserId();
      debugPrint('HomeService: userId=$userId, calling /api/user/$userId/home');
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/home'),
            headers: await _headersWithToken(),
          )
          .timeout(_timeout);

      debugPrint('Home response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return HomeModel.fromJson(data);
      } else {
        String msg = 'Server error (${response.statusCode})';
        try {
          final err = jsonDecode(response.body);
          if (err is Map) {
            msg = err['message'] ?? err['error'] ?? msg;
          }
        } catch (_) {}
        throw Exception(msg);
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
