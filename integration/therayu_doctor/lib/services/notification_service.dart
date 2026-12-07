import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

class DoctorNotification {
  final int id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  DoctorNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory DoctorNotification.fromJson(Map<String, dynamic> j) {
    return DoctorNotification(
      id: j['id'] as int? ?? 0,
      title: j['title'] as String? ?? '',
      body: j['body'] as String? ?? '',
      isRead: j['isRead'] as bool? ?? false,
      createdAt: j['createdAt'] != null
          ? DateTime.tryParse(j['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class NotificationService {
  static final String _base = '$doctorServerIP/api/doctor';
  final _storage = const FlutterSecureStorage();
  final _timeout = const Duration(seconds: 15);

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<int> _drId() async {
    final s = await _storage.read(key: 'doctorId') ?? '0';
    var id = int.tryParse(s) ?? 0;
    // Self-heal the id when it isn't cached yet (non-splash entry).
    if (id <= 0) id = await SessionService.instance.ensureDoctorId() ?? 0;
    return id;
  }

  Future<List<DoctorNotification>> fetchNotifications() async {
    final drId = await _drId();
    final resp = await http
        .get(
          Uri.parse('$_base/$drId/notifications'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    if (resp.statusCode == 200) {
      final List<dynamic> data = jsonDecode(resp.body) as List;
      return data
          .map((e) => DoctorNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<void> markRead(int notifId) async {
    final drId = await _drId();
    await http
        .patch(
          Uri.parse('$_base/$drId/notifications/$notifId/read'),
          headers: await _headers(),
        )
        .timeout(_timeout);
  }
}
