import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/session_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

class ChatMessageModel {
  final int id;
  final String senderRole;
  final int senderId;
  final String content;
  final DateTime sentAt;

  const ChatMessageModel({
    required this.id,
    required this.senderRole,
    required this.senderId,
    required this.content,
    required this.sentAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      senderRole: json['senderRole'] as String? ?? '',
      senderId: (json['senderId'] as num?)?.toInt() ?? 0,
      content: json['content'] as String? ?? '',
      sentAt: json['sentAt'] != null
          ? DateTime.tryParse(json['sentAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class ChatService {
  static final String _base = '$doctorServerIP/api/doctor';
  static const _timeout = Duration(seconds: 20);
  final _storage = const FlutterSecureStorage();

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

  Future<List<ChatMessageModel>> getMessages(int appointmentId) async {
    final drId = await _drId();
    final response = await http
        .get(
          Uri.parse('$_base/$drId/appointment/$appointmentId/messages'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final list = jsonDecode(response.body) as List;
      return list
          .cast<Map<String, dynamic>>()
          .map(ChatMessageModel.fromJson)
          .toList();
    }
    throw Exception('Failed to load messages (${response.statusCode})');
  }

  Future<void> sendMessage(int appointmentId, String content) async {
    final drId = await _drId();
    final response = await http
        .post(
          Uri.parse('$_base/$drId/appointment/$appointmentId/messages'),
          headers: await _headers(),
          body: jsonEncode({'content': content}),
        )
        .timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to send message (${response.statusCode})');
    }
  }
}
