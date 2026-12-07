import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/msg91_otp_service.dart';
import 'package:therayu_doctor/services/push_notification_service.dart';
import 'package:therayu_doctor/utils/constants.dart';

class AuthApis {
  final baseUrl = '$adminServerIP/admin/auth';
  FlutterSecureStorage storage = const FlutterSecureStorage();
  final Duration requestTimeoutDuration = const Duration(seconds: 5);

  void _showSnackBar({
    required BuildContext context,
    required String message,
    required bool isSuccess,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green[600] : Colors.red[600],
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Pulls the backend's own `message` out of an error body, when there is
  /// one worth showing. The admin service's error responses are already
  /// curated user-facing text ("Invalid OTP. Please try again.", "Too many
  /// OTP requests...", "Mobile number already registered") — showing that
  /// instead of a generic bucketed string is the difference between a user
  /// seeing "Something went wrong" for five different real reasons and
  /// seeing the one that actually happened.
  String? _serverMessage(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map && decoded['message'] is String) {
        final message = (decoded['message'] as String).trim();
        if (message.isNotEmpty) return message;
      }
    } catch (_) {
      // Not JSON (a timeout placeholder body, an HTML error page, etc.) —
      // fall through to the generic mapping below.
    }
    return null;
  }

  String _friendlyError(int statusCode, {String action = 'request', String? serverMessage}) {
    switch (statusCode) {
      case 400:
        if (action == 'verify') return 'Incorrect OTP. Please try again.';
        return serverMessage ?? 'Invalid details. Please check your input and try again.';
      case 401:
        return 'Incorrect OTP. Please try again.';
      case 403:
        return 'Access denied. Please contact support.';
      case 404:
        if (action == 'signin') {
          return 'Phone number not registered. Please sign up first.';
        }
        return serverMessage ?? 'Something went wrong. Please try again.';
      case 408:
        return 'Connection timed out. Please check your internet and try again.';
      case 409:
        if (action == 'signup') {
          return 'This number is already registered. Please log in instead.';
        }
        return 'A conflict occurred. Please try again.';
      case 500:
      case 502:
      case 503:
        return 'Server error. Please try again in a moment.';
      default:
        return serverMessage ?? 'Something went wrong. Please try again.';
    }
  }

  void roleIsNotSet({required BuildContext context}) {
    _showSnackBar(
      context: context,
      message: 'Role is not set. Please select a role or restart the app.',
      isSuccess: false,
    );
  }

  Future<bool> isConnectedToInternet({required BuildContext context}) async {
    final connectivityResult = await Connectivity().checkConnectivity();
    // connectivity_plus only reports the network *interface* state, and its
    // first call right after a cold start can briefly report `none` even when
    // online — which falsely blocked the first login/OTP attempt. If an
    // interface is present we proceed; if it reports none we confirm with a
    // real reachability lookup before showing the offline message.
    final hasInterface =
        !connectivityResult.every((r) => r == ConnectivityResult.none);
    if (hasInterface) return true;

    try {
      final lookup = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      if (lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty) return true;
    } catch (_) {
      // fall through to the offline message
    }

    debugPrint('No internet connection');
    if (context.mounted) {
      _showSnackBar(
        context: context,
        message: 'No internet connection.',
        isSuccess: false,
      );
    }
    return false;
  }

  Future<void> signUp({
    required String mobile,
    required String email,
    required String otp,
    required Future<Object?> Function() redirectTo,
    required BuildContext context,
  }) async {
    String? role = await storage.read(key: 'role');
    if (role == null) {
      if (context.mounted) roleIsNotSet(context: context);
      return;
    }

    final jsonBody = json.encode({
      'mobile': mobile,
      'email': email,
      'otp': otp,
      'role': role,
    });

    if (!context.mounted) return;
    if (!await isConnectedToInternet(context: context)) return;

    final http.Response response = await http
        .post(
          Uri.parse('$baseUrl/signup'),
          headers: {'Content-Type': 'application/json'},
          body: jsonBody,
        )
        .timeout(
          requestTimeoutDuration,
          onTimeout: () => http.Response('timeout', 408),
        );

    debugPrint('signUp ${response.statusCode}: ${response.body}');
    if (!context.mounted) return;

    if (response.statusCode == 200) {
      _showSnackBar(context: context, message: 'Registration successful!', isSuccess: true);
      final decodedBody = json.decode(response.body);
      await AuthService.saveToken(decodedBody['accessToken']);
      await AuthService.saveUserRole(role);
      await AuthService.saveUserEmail(email);
      await storage.write(key: 'accessToken', value: decodedBody['accessToken']);
      await storage.write(
        key: 'expiresIn',
        value: DateTime.now()
            .add(Duration(seconds: decodedBody['expiresIn']))
            .toIso8601String(),
      );
      await storage.write(key: 'refreshToken', value: decodedBody['refreshToken']);
      await redirectTo();
    } else {
      _showSnackBar(
        context: context,
        message: _friendlyError(response.statusCode,
            action: 'signup', serverMessage: _serverMessage(response.body)),
        isSuccess: false,
      );
    }
  }

  Future<void> signIn({
    required String mobile,
    required String otp,
    required Future<Object?> Function() redirectTo,
    required BuildContext context,
  }) async {
    String? role = await storage.read(key: 'role');
    if (!context.mounted) return;
    if (role == null) {
      roleIsNotSet(context: context);
    } else {
      // The body data
      final Map<String, String> body = {
        "mobile": mobile,
        "otp": otp,
        "role": role,
      };
      // Encode the body to JSON
      final jsonBody = json.encode(body);

      debugPrint("Calling $baseUrl/signin");

      if (await isConnectedToInternet(context: context)) {
        // Make the POST request
        final http.Response response = await http
            .post(
              Uri.parse('$baseUrl/signin'),
              headers: {'Content-Type': 'application/json'},
              body: jsonBody,
            )
            .timeout(
              requestTimeoutDuration,
              onTimeout: () {
                return http.Response(
                  'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
                  408,
                );
              },
            );

        debugPrint(
          "Response : ${response.statusCode} : ${response.body.toString()}",
        );
        if (!context.mounted) return;
        _showSnackBar(
          context: context,
          message: response.statusCode == 200
              ? "Login successful"
              : _friendlyError(response.statusCode,
                  action: 'signin', serverMessage: _serverMessage(response.body)),
          isSuccess: response.statusCode == 200,
        );
        if (response.statusCode == 200) {
          final decodedBody = json.decode(response.body);

          storage.write(key: 'accessToken', value: decodedBody['accessToken']);
          storage.write(
            key: 'expiresIn',
            value: DateTime.now()
                .add(Duration(seconds: decodedBody['expiresIn']))
                .toIso8601String(),
          );
          storage.write(
            key: 'refreshToken',
            value: decodedBody['refreshToken'],
          );
          String? accessToken = await storage.read(key: "accessToken");
          int statusCode = 0;
          if (accessToken != null) {
            statusCode = await requestDoctorId();
          }
          // Only a confirmed 404 ("no profile row yet") means this account
          // genuinely needs the registration wizard. Anything else — a
          // timeout, a dropped connection, a momentary 5xx (statusCode 408,
          // -1, 500...) — is transient and must not be treated the same way:
          // that was sending already-registered doctors back to "fill
          // registration details" on every flaky network blip. Home already
          // self-heals a missing cached doctorId, so it's safe to proceed
          // there and let it retry.
          if (statusCode == 404) {
            final r = (await storage.read(key: "role"))?.toUpperCase();
            if (!context.mounted) return;
            if (r == "DOCTOR") {
              Navigator.pushNamedAndRemoveUntil(
                context,
                "update_doctor_profile",
                (Route<dynamic> route) => false,
              );
            } else if (r == "INSTRUCTOR") {
              Navigator.pushNamedAndRemoveUntil(
                context,
                "update_yoga_profile",
                (Route<dynamic> route) => false,
              );
            }
          } else {
            // Session is fully established (doctor id stored) — register the
            // FCM device token so pushes arrive even when the app is closed.
            unawaited(PushNotificationService.instance.registerToken());
            // Calling Navigator
            await redirectTo();
          }
        }
      }
    }
  }

  Future<void> requestOTP({
    required String mobile,
    required String purpose,
    required Future<Object?> Function() redirectTo,
    required BuildContext context,
  }) async {
    String? role = await storage.read(key: 'role');
    if (role == null) {
      if (context.mounted) roleIsNotSet(context: context);
      return;
    }

    final jsonBody = json.encode({
      'mobile': mobile,
      'purpose': purpose,
      'role': role,
    });

    if (!context.mounted) return;
    if (!await isConnectedToInternet(context: context)) return;

    final http.Response response = await http
        .post(
          Uri.parse('$baseUrl/request-otp'),
          headers: {'Content-Type': 'application/json'},
          body: jsonBody,
        )
        .timeout(
          requestTimeoutDuration,
          onTimeout: () => http.Response('timeout', 408),
        );

    debugPrint('requestOTP ${response.statusCode}: ${response.body}');
    if (!context.mounted) return;

    if (response.statusCode == 200) {
      // The backend has confirmed the number is in the right state for this
      // purpose (already registered for SIGNIN, not yet for SIGNUP). Only then
      // is it worth spending an SMS.
      final sent = await Msg91OtpService.send(mobile);
      if (!context.mounted) return;
      if (!sent.ok) {
        _showSnackBar(context: context, message: sent.error!, isSuccess: false);
        return;
      }
      _showSnackBar(context: context, message: 'OTP sent successfully.', isSuccess: true);
      await redirectTo();
    } else {
      _showSnackBar(
        context: context,
        message: _friendlyError(response.statusCode,
            action: 'otp', serverMessage: _serverMessage(response.body)),
        isSuccess: false,
      );
    }
  }

  // Request email OTP — sent by us via SES, unlike the phone path where
  // MSG91 delivers it; this call is what actually triggers that send.
  Future<void> requestEmailOTP({
    required String email,
    required String purpose,
    required Future<Object?> Function() redirectTo,
    required BuildContext context,
  }) async {
    String? role = await storage.read(key: 'role');
    if (role == null) {
      if (context.mounted) roleIsNotSet(context: context);
      return;
    }

    final jsonBody = json.encode({'email': email, 'purpose': purpose, 'role': role});

    if (!context.mounted) return;
    if (!await isConnectedToInternet(context: context)) return;

    final http.Response response = await http
        .post(
          Uri.parse('$baseUrl/email/request-otp'),
          headers: {'Content-Type': 'application/json'},
          body: jsonBody,
        )
        .timeout(
          requestTimeoutDuration,
          onTimeout: () => http.Response('timeout', 408),
        );

    debugPrint('requestEmailOTP ${response.statusCode}: ${response.body}');
    if (!context.mounted) return;

    if (response.statusCode == 200) {
      _showSnackBar(context: context, message: 'Verification code sent.', isSuccess: true);
      await redirectTo();
    } else {
      _showSnackBar(
        context: context,
        message: _friendlyError(response.statusCode,
            action: 'otp', serverMessage: _serverMessage(response.body)),
        isSuccess: false,
      );
    }
  }

  /// Signs in with an emailed OTP. Same doctorId self-heal / 404-means-needs-
  /// registration handling as [signIn], one field over.
  Future<void> signInWithEmail({
    required String email,
    required String otp,
    required Future<Object?> Function() redirectTo,
    required BuildContext context,
  }) async {
    String? role = await storage.read(key: 'role');
    if (!context.mounted) return;
    if (role == null) {
      roleIsNotSet(context: context);
      return;
    }

    final jsonBody = json.encode({"email": email, "otp": otp, "role": role});
    debugPrint("Calling $baseUrl/email/signin");

    if (!await isConnectedToInternet(context: context)) return;

    final http.Response response = await http
        .post(
          Uri.parse('$baseUrl/email/signin'),
          headers: {'Content-Type': 'application/json'},
          body: jsonBody,
        )
        .timeout(
          requestTimeoutDuration,
          onTimeout: () => http.Response('timeout', 408),
        );

    debugPrint("Response : ${response.statusCode} : ${response.body}");
    if (!context.mounted) return;

    if (response.statusCode == 200) {
      _showSnackBar(context: context, message: "Login successful", isSuccess: true);
      final decodedBody = json.decode(response.body);

      storage.write(key: 'accessToken', value: decodedBody['accessToken']);
      storage.write(
        key: 'expiresIn',
        value: DateTime.now()
            .add(Duration(seconds: decodedBody['expiresIn']))
            .toIso8601String(),
      );
      storage.write(key: 'refreshToken', value: decodedBody['refreshToken']);
      String? accessToken = await storage.read(key: "accessToken");
      int statusCode = 0;
      if (accessToken != null) {
        statusCode = await requestDoctorId();
      }
      if (statusCode == 404) {
        final r = (await storage.read(key: "role"))?.toUpperCase();
        if (!context.mounted) return;
        if (r == "DOCTOR") {
          Navigator.pushNamedAndRemoveUntil(
              context, "update_doctor_profile", (Route<dynamic> route) => false);
        } else if (r == "INSTRUCTOR") {
          Navigator.pushNamedAndRemoveUntil(
              context, "update_yoga_profile", (Route<dynamic> route) => false);
        }
      } else {
        unawaited(PushNotificationService.instance.registerToken());
        await redirectTo();
      }
      return;
    }

    _showSnackBar(
      context: context,
      message: _friendlyError(response.statusCode,
          action: 'signin', serverMessage: _serverMessage(response.body)),
      isSuccess: false,
    );
  }

  /// Completes registration with a verified email OTP plus a mobile number
  /// the user still has to supply — every account needs both an email and a
  /// phone on file, the same rule [signUp] enforces the other way around by
  /// requiring email there.
  Future<void> signUpWithEmail({
    required String email,
    required String otp,
    required String mobile,
    required Future<Object?> Function() redirectTo,
    required BuildContext context,
  }) async {
    String? role = await storage.read(key: 'role');
    if (role == null) {
      if (context.mounted) roleIsNotSet(context: context);
      return;
    }

    final jsonBody = json.encode({"email": email, "otp": otp, "mobile": mobile, "role": role});

    if (!context.mounted) return;
    if (!await isConnectedToInternet(context: context)) return;

    final http.Response response = await http
        .post(
          Uri.parse('$baseUrl/email/signup'),
          headers: {'Content-Type': 'application/json'},
          body: jsonBody,
        )
        .timeout(
          requestTimeoutDuration,
          onTimeout: () => http.Response('timeout', 408),
        );

    debugPrint('signUpWithEmail ${response.statusCode}: ${response.body}');
    if (!context.mounted) return;

    if (response.statusCode == 200) {
      _showSnackBar(context: context, message: 'Registration successful!', isSuccess: true);
      final decodedBody = json.decode(response.body);
      await AuthService.saveToken(decodedBody['accessToken']);
      await AuthService.saveUserRole(role);
      await storage.write(key: 'accessToken', value: decodedBody['accessToken']);
      await storage.write(
        key: 'expiresIn',
        value: DateTime.now()
            .add(Duration(seconds: decodedBody['expiresIn']))
            .toIso8601String(),
      );
      await storage.write(key: 'refreshToken', value: decodedBody['refreshToken']);
      await redirectTo();
    } else {
      _showSnackBar(
        context: context,
        message: _friendlyError(response.statusCode,
            action: 'signup', serverMessage: _serverMessage(response.body)),
        isSuccess: false,
      );
    }
  }

  Future<int> getNewAccessToken({required BuildContext context}) async {
    String? refreshToken = await storage.read(key: 'refreshToken');
    if (refreshToken == null) return 500;

    if (!context.mounted) return 500;
    if (!await isConnectedToInternet(context: context)) return 500;

    final http.Response response = await http
        .post(
          Uri.parse('$baseUrl/refresh'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'refreshToken': refreshToken}),
        )
        .timeout(
          requestTimeoutDuration,
          onTimeout: () => http.Response('timeout', 408),
        );

    debugPrint('refresh ${response.statusCode}: ${response.body}');

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      await storage.write(key: 'accessToken', value: body['accessToken']);
      await storage.write(
        key: 'expiresIn',
        value: DateTime.now()
            .add(Duration(seconds: body['expiresIn']))
            .toIso8601String(),
      );
      await storage.write(key: 'refreshToken', value: body['refreshToken']);
    } else if (response.statusCode == 400 || response.statusCode == 401) {
      await storage.deleteAll();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          'role_selector',
          (Route<dynamic> route) => false,
        );
      }
    }
    return response.statusCode;
  }

  /// Current phone/email/loginMethod for the signed-in user — powers the
  /// "Login Method" settings screen.
  Future<Map<String, String>?> fetchMe({required BuildContext context}) async {
    final accessToken = await storage.read(key: 'accessToken');
    if (accessToken == null) return null;
    try {
      final response = await http.get(
        Uri.parse('$adminServerIP/admin/auth/me'),
        headers: {'Authorization': 'Bearer $accessToken'},
      ).timeout(requestTimeoutDuration);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k, (v ?? '').toString()));
      }
    } catch (e) {
      debugPrint('fetchMe error: $e');
    }
    return null;
  }

  /// Switches which OTP channel this account signs in with, after proving
  /// ownership of the target channel with a fresh OTP.
  Future<bool> changeLoginMethod({
    required String targetMethod,
    required String otp,
    required BuildContext context,
  }) async {
    final accessToken = await storage.read(key: 'accessToken');
    if (accessToken == null) return false;
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/change-login-method'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
            body: json.encode({'targetMethod': targetMethod, 'otp': otp}),
          )
          .timeout(requestTimeoutDuration);
      if (response.statusCode == 200) {
        if (context.mounted) {
          _showSnackBar(context: context, message: 'Login method updated', isSuccess: true);
        }
        return true;
      }
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: _friendlyError(response.statusCode,
              action: 'verify', serverMessage: _serverMessage(response.body)),
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint('changeLoginMethod error: $e');
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: 'Network error. Please check your internet and try again.',
          isSuccess: false,
        );
      }
    }
    return false;
  }

  Future<int> requestDoctorId() async {
    String? accessToken = await storage.read(key: 'accessToken');
    if (accessToken == null) return -1;

    try {
      final http.Response response = await http
          .get(
            Uri.parse('$adminServerIP/admin/user/get_id'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response('timeout', 408),
          );

      debugPrint('requestDoctorId ${response.statusCode}: ${response.body}');
      if (response.statusCode == 200) {
        await storage.write(key: 'doctorId', value: response.body);
      }
      return response.statusCode;
    } catch (e) {
      debugPrint('requestDoctorId error: $e');
      return -1;
    }
  }
}
