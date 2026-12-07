import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class AuthService {
  // Create storage instance
  static const _storage = FlutterSecureStorage();

  // Keys for secure storage
  static const String _tokenKey = 'accessToken';
  static const String _doctorIdKey = 'doctorId';
  static const String _userRoleKey = 'role';
  static const String _userEmailKey = 'user_email';
  static const String _specialisationKey = 'doctor_specialisation';
  static const String _qualificationKey = 'doctor_qualification';

  // token management

  /// Save JWT token after successful login
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Get stored JWT token
  /// Returns null if not logged in
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // doctor ID management

  /// Save doctor ID after login
  static Future<void> saveDoctorId(int doctorId) async {
    await _storage.write(key: _doctorIdKey, value: doctorId.toString());
  }

  /// Get stored doctor ID
  /// Returns null if not available
  static Future<int?> getDoctorId() async {
    final value = await _storage.read(key: _doctorIdKey);
    return value != null ? int.tryParse(value) : null;
  }

  // user role management

  /// Save user role
  static Future<void> saveUserRole(String role) async {
    await _storage.write(key: _userRoleKey, value: role);
  }

  /// Get user role
  static Future<String?> getUserRole() async {
    return await _storage.read(key: _userRoleKey);
  }

  /// Save user email
  static Future<void> saveUserEmail(String email) async {
    await _storage.write(key: _userEmailKey, value: email);
  }

  /// Get user email
  static Future<String?> getUserEmail() async {
    return await _storage.read(key: _userEmailKey);
  }

  /// Cache the logged-in doctor's specialisation (used to decide which
  /// assessment types to offer).
  static Future<void> saveDoctorSpecialisation(String specialisation) async {
    await _storage.write(key: _specialisationKey, value: specialisation);
  }

  static Future<String?> getDoctorSpecialisation() async {
    return await _storage.read(key: _specialisationKey);
  }

  /// Cache the logged-in doctor's qualification/degree (e.g. "BPT, MPT (Ortho)",
  /// "BAMS, MD") — used with specialisation to decide assessment access.
  static Future<void> saveDoctorQualification(String qualification) async {
    await _storage.write(key: _qualificationKey, value: qualification);
  }

  static Future<String?> getDoctorQualification() async {
    return await _storage.read(key: _qualificationKey);
  }

  // logout and clear data

  /// Clear all authentication data
  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _doctorIdKey);
    await _storage.delete(key: _userRoleKey);
    await _storage.delete(key: _userEmailKey);
    await _storage.delete(key: _specialisationKey);
    await _storage.delete(key: _qualificationKey);
  }

  /// Clear all stored data (nuclear)
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // ==================== JWT TOKEN PARSING ====================

  /// Parse JWT token to extract claims
  /// Returns null if token is invalid or malformed
  static Map<String, dynamic>? parseJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        debugPrint('Invalid JWT format: expected 3 parts, got ${parts.length}');
        return null;
      }

      final payload = parts[1];

      // Normalize Base64URL to Base64
      var normalized = payload.replaceAll('-', '+').replaceAll('_', '/');

      // Add padding if needed
      switch (normalized.length % 4) {
        case 2:
          normalized += '==';
          break;
        case 3:
          normalized += '=';
          break;
      }

      final decoded = utf8.decode(base64.decode(normalized));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error parsing JWT: $e');
      return null;
    }
  }

  /// Extract doctor ID from JWT token
  /// Checks both 'sub' and 'userId' claims
  static int? extractDoctorIdFromToken(String token) {
    final claims = parseJwt(token);
    if (claims == null) return null;

    // Try multiple possible claim names
    final doctorId =
        claims['sub'] ??
        claims['userId'] ??
        claims['doctorId'] ??
        claims['user_id'];

    if (doctorId == null) {
      debugPrint(
        'Doctor ID not found in JWT claims. Available claims: ${claims.keys}',
      );
      return null;
    }

    return int.tryParse(doctorId.toString());
  }

  /// Extract user role from JWT token
  /// Checks both 'role' and 'authorities' claims
  static String? extractRoleFromToken(String token) {
    final claims = parseJwt(token);
    if (claims == null) return null;

    // Try different claim names
    final role = claims['role'] ?? claims['authorities'] ?? claims['scope'];

    if (role == null) {
      debugPrint('Role not found in JWT claims. Available claims: ${claims.keys}');
      return null;
    }

    // Handle both string and list formats
    if (role is List) {
      return role.isNotEmpty ? role.first.toString() : null;
    }

    return role.toString();
  }

  /// Extract token expiration time
  /// Returns DateTime or null if exp claim not found
  static DateTime? extractExpirationFromToken(String token) {
    final claims = parseJwt(token);
    if (claims == null) return null;

    final exp = claims['exp'];
    if (exp == null) return null;

    // JWT exp is in seconds since epoch
    return DateTime.fromMillisecondsSinceEpoch(
      int.parse(exp.toString()) * 1000,
    );
  }

  /// Check if token is expired
  static bool isTokenExpired(String token) {
    final expiration = extractExpirationFromToken(token);
    if (expiration == null) return true; // Treat as expired if can't parse

    return DateTime.now().isAfter(expiration);
  }

  // Validate token format and expiration // Returns true if token is valid and not expired
  static bool isTokenValid(String token) {
    if (token.isEmpty) return false;

    final claims = parseJwt(token);
    if (claims == null) return false;

    return !isTokenExpired(token);
  }

  // Get all claims from token for debugging
  static void debugTokenClaims(String token) {
    final claims = parseJwt(token);
    if (claims == null) {
      debugPrint('---Invalid token');
      return;
    }

    debugPrint('---JWT Claims:');
    claims.forEach((key, value) {
      debugPrint('  $key: $value');
    });

    final expiration = extractExpirationFromToken(token);
    if (expiration != null) {
      final timeLeft = expiration.difference(DateTime.now());
      debugPrint('---Expires in: ${timeLeft.inMinutes} minutes');
    }
  }

  // helper methods

  // Save complete login response
  static Future<void> saveLoginData({
    required String token,
    required int doctorId,
    String? role,
    String? email,
  }) async {
    await saveToken(token);
    await saveDoctorId(doctorId);
    if (role != null) await saveUserRole(role);
    if (email != null) await saveUserEmail(email);
  }

  // Get user data
  static Future<Map<String, dynamic>> getUserData() async {
    return {
      'token': await getToken(),
      'doctorId': await getDoctorId(),
      'role': await getUserRole(),
      'email': await getUserEmail(),
      'isLoggedIn': await isLoggedIn(),
    };
  }

  // secure storage initialization

  /// Initialize secure storage with custom options (optional)
  static Future<void> initializeSecureStorage({
    IOSOptions? iosOptions,
    AndroidOptions? androidOptions,
  }) async {
    // configure secure storage options here if needed
  }

}
