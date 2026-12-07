import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/models/transaction_model.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';

class TransactionService {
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

  Future<List<TransactionModel>> getUserTransactions() async {
    try {
      final userId = await _getUserId();
      final uri = Uri.parse('${AppConstant.baseUserUrl}/api/user/$userId/transactions');
      final response = await http
          .get(uri, headers: await _authHeaders())
          .timeout(_timeout);

      debugPrint('Transactions: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list
            .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load transactions: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No internet connection.');
    } catch (e) {
      rethrow;
    }
  }
}
