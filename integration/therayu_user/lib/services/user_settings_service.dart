import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';

class UserSettingsModel {
  final bool notificationsEnabled;
  final bool appointmentReminders;
  final bool sessionReminders;
  final String language;

  const UserSettingsModel({
    this.notificationsEnabled = true,
    this.appointmentReminders = true,
    this.sessionReminders = true,
    this.language = 'English',
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) =>
      UserSettingsModel(
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        appointmentReminders: json['appointmentReminders'] as bool? ?? true,
        sessionReminders: json['sessionReminders'] as bool? ?? true,
        language: json['language'] as String? ?? 'English',
      );

  Map<String, dynamic> toJson() => {
        'notificationsEnabled': notificationsEnabled,
        'appointmentReminders': appointmentReminders,
        'sessionReminders': sessionReminders,
        'language': language,
      };

  UserSettingsModel copyWith({
    bool? notificationsEnabled,
    bool? appointmentReminders,
    bool? sessionReminders,
    String? language,
  }) =>
      UserSettingsModel(
        notificationsEnabled:
            notificationsEnabled ?? this.notificationsEnabled,
        appointmentReminders: appointmentReminders ?? this.appointmentReminders,
        sessionReminders: sessionReminders ?? this.sessionReminders,
        language: language ?? this.language,
      );
}

class UserSettingsService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 15);

  Future<int> _getUserId() async {
    final raw = await _storage.read(key: 'userId');
    var id = int.tryParse(raw ?? '');
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id == null || id <= 0) id = await SessionService.instance.ensureUserId();
    if (id == null || id <= 0) throw Exception('User not authenticated');
    return id;
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<UserSettingsModel> getSettings() async {
    try {
      final userId = await _getUserId();
      final uri =
          Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/settings');
      final response = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);

      debugPrint('Settings GET: ${response.statusCode}');

      if (response.statusCode == 200) {
        return UserSettingsModel.fromJson(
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

  Future<UserSettingsModel> updateSettings(UserSettingsModel settings) async {
    try {
      final userId = await _getUserId();
      final uri =
          Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/settings');
      final response = await http
          .put(
            uri,
            headers: await _authHeaders(),
            body: jsonEncode(settings.toJson()),
          )
          .timeout(_timeout);

      debugPrint('Settings PUT: ${response.statusCode}');

      if (response.statusCode == 200) {
        return UserSettingsModel.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('Update failed: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
