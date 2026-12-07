import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/services/call_notification_service.dart'
    if (dart.library.html) 'package:therayu_user/services/call_notification_service_stub.dart';
import 'package:therayu_user/services/msg91_otp_service.dart';
import 'package:therayu_user/services/push_notification_service.dart';
import 'package:therayu_user/utils/constants.dart';

class AuthApis {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  final Duration requestTimeoutDuration = const Duration(seconds: 10);

  // Default role
  final String defaultRole = "PATIENT";

  // Check internet connectivity
  Future<bool> isConnectedToInternet({required BuildContext context}) async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      debugPrint('No internet connection');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No internet connection")));
      }
      return false;
    }
    debugPrint('Connected to internet');
    return true;
  }

  // Request OTP
  Future<void> requestOTP({
    required String mobile,
    required String purpose,
    required BuildContext context,
    required VoidCallback onSuccess,
  }) async {
    if (!await isConnectedToInternet(context: context)) return;

    // Get role from storage or use default
    String? role = await storage.read(key: 'role') ?? defaultRole;

    final Map<String, String> body = {
      "mobile": mobile,
      "purpose": purpose.toUpperCase(), // SIGNIN or SIGNUP
      "role": role.toUpperCase(),
    };

    final jsonBody = json.encode(body);
    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/request-otp");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/request-otp'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("---Response: ${response.statusCode}");
      debugPrint("---Response body: ${response.body}");

      if (!context.mounted) return;

      if (response.statusCode == 200) {
        // The backend has confirmed the number is in the right state for this
        // purpose (already registered for SIGNIN, not yet for SIGNUP). Only
        // then is it worth spending an SMS.
        final sent = await Msg91OtpService.send(mobile);
        if (!context.mounted) return;
        if (!sent.ok) {
          _showSnackBar(context: context, message: sent.error!, isSuccess: false);
          return;
        }
        _showSnackBar(context: context, message: "OTP sent successfully", isSuccess: true);
        onSuccess();
      } else {
        if (context.mounted) {
          _showSnackBar(
            context: context,
            message: _friendlyError(response.statusCode,
                action: 'otp', serverMessage: _serverMessage(response.body)),
            isSuccess: false,
          );
        }
      }
    } catch (e) {
      debugPrint("---Error requesting OTP: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
  }

  // Sign Up
  Future<void> signUp({
    required String mobile,
    required String otp,
    required BuildContext context,
    String email = "",
  }) async {
    if (!await isConnectedToInternet(context: context)) return;

    // Get role from storage or use default
    String? role = await storage.read(key: 'role') ?? defaultRole;

    final Map<String, String> body = {
      "mobile": mobile,
      "email": email,
      "otp": otp,
      "role": role.toUpperCase(),
    };

    final jsonBody = json.encode(body);
    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/signup");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("📥 Response: ${response.statusCode}");
      debugPrint("📄 Response body: ${response.body}");

      if (!context.mounted) return;

      if (response.statusCode == 200) {
        final decodedBody = json.decode(response.body);

        await storage.write(
          key: 'accessToken',
          value: decodedBody['accessToken'],
        );

        await storage.write(
          key: 'expiresIn',
          value: DateTime.now()
              .add(Duration(seconds: decodedBody['expiresIn'] ?? 3600))
              .toIso8601String(),
        );
        await storage.write(
          key: 'refreshToken',
          value: decodedBody['refreshToken'],
        );
        await storage.write(key: 'role', value: decodedBody['role'] ?? role);
        await storage.write(key: 'mobile', value: mobile);
        await storage.delete(key: 'userId');

        _showSnackBar(
          context: context,
          message: "Registration successful!",
          isSuccess: true,
        );

        // Redirect to create account page
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/',
            (Route<dynamic> route) => false,
          );
        }
      } else {
        if (context.mounted) {
          _showSnackBar(
            context: context,
            message: _friendlyError(response.statusCode,
                action: 'signup', serverMessage: _serverMessage(response.body)),
            isSuccess: false,
          );
        }
      }
    } catch (e) {
      debugPrint("---Error during signup: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
  }

  // Sign In
  Future<void> signIn({
    required String mobile,
    required String otp,
    required BuildContext context,
  }) async {
    if (!await isConnectedToInternet(context: context)) return;

    // Get role from storage or use default
    String? role = await storage.read(key: 'role') ?? defaultRole;

    final Map<String, String> body = {
      "mobile": mobile,
      "otp": otp,
      "role": role.toUpperCase(),
    };

    final jsonBody = json.encode(body);
    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/signin");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/signin'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("---Response: ${response.statusCode} : ${response.body}");

      if (!context.mounted) return;

      if (response.statusCode == 200) {
        final decodedBody = json.decode(response.body);

        // Store tokens based on your backend's AuthResponse structure
        await storage.write(
          key: 'accessToken',
          value: decodedBody['accessToken'],
        );
        await storage.write(
          key: 'expiresIn',
          value: DateTime.now()
              .add(Duration(seconds: decodedBody['expiresIn'] ?? 3600))
              .toIso8601String(),
        );
        await storage.write(
          key: 'refreshToken',
          value: decodedBody['refreshToken'],
        );
        await storage.write(key: 'role', value: decodedBody['role'] ?? role);
        await storage.write(key: 'mobile', value: mobile);
        await storage.delete(key: 'userId');

        _showSnackBar(
          context: context,
          message: "Login successful!",
          isSuccess: true,
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/',
          (Route<dynamic> route) => false,
        );
      } else {
        if (context.mounted) {
          _showSnackBar(
            context: context,
            message: _friendlyError(response.statusCode,
                action: 'signin', serverMessage: _serverMessage(response.body)),
            isSuccess: false,
          );
        }
      }
    } catch (e) {
      debugPrint("---Error during signin: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
  }

  // Request email OTP — sent by us via SES, unlike the phone path where
  // MSG91 delivers it; the backend call below is what actually triggers
  // that send, there's no separate client-side "send" step here.
  Future<void> requestEmailOTP({
    required String email,
    required String purpose,
    required BuildContext context,
    required VoidCallback onSuccess,
  }) async {
    if (!await isConnectedToInternet(context: context)) return;

    String? role = await storage.read(key: 'role') ?? defaultRole;
    final jsonBody = json.encode({
      "email": email,
      "purpose": purpose.toUpperCase(),
      "role": role.toUpperCase(),
    });
    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/email/request-otp");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/email/request-otp'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("---Response: ${response.statusCode} : ${response.body}");
      if (!context.mounted) return;

      if (response.statusCode == 200) {
        _showSnackBar(context: context, message: "Verification code sent", isSuccess: true);
        onSuccess();
      } else {
        _showSnackBar(
          context: context,
          message: _friendlyError(response.statusCode,
              action: 'otp', serverMessage: _serverMessage(response.body)),
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint("---Error requesting email OTP: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
  }

  /// Signs in with an emailed OTP. Same token storage + home navigation as
  /// [signIn], one field over.
  Future<void> signInWithEmail({
    required String email,
    required String otp,
    required BuildContext context,
  }) async {
    if (!await isConnectedToInternet(context: context)) return;

    String? role = await storage.read(key: 'role') ?? defaultRole;
    final jsonBody = json.encode({"email": email, "otp": otp, "role": role.toUpperCase()});
    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/email/signin");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/email/signin'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("---Response: ${response.statusCode} : ${response.body}");
      if (!context.mounted) return;

      if (response.statusCode == 200) {
        final decodedBody = json.decode(response.body);
        await storage.write(key: 'accessToken', value: decodedBody['accessToken']);
        await storage.write(
          key: 'expiresIn',
          value: DateTime.now()
              .add(Duration(seconds: decodedBody['expiresIn'] ?? 3600))
              .toIso8601String(),
        );
        await storage.write(key: 'refreshToken', value: decodedBody['refreshToken']);
        await storage.write(key: 'role', value: decodedBody['role'] ?? role);
        await storage.delete(key: 'mobile');
        await storage.delete(key: 'userId');

        _showSnackBar(context: context, message: "Login successful!", isSuccess: true);
        Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
      } else {
        _showSnackBar(
          context: context,
          message: _friendlyError(response.statusCode,
              action: 'signin', serverMessage: _serverMessage(response.body)),
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint("---Error during email signin: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
  }

  /// Completes registration with a verified email OTP plus a mobile number
  /// the user still has to supply — every account needs both an email and a
  /// phone on file, the same rule [signUp] enforces the other way around by
  /// requiring email there.
  Future<void> signUpWithEmail({
    required String email,
    required String otp,
    required String mobile,
    required BuildContext context,
  }) async {
    if (!await isConnectedToInternet(context: context)) return;

    String? role = await storage.read(key: 'role') ?? defaultRole;
    final jsonBody = json.encode({
      "email": email,
      "otp": otp,
      "mobile": mobile,
      "role": role.toUpperCase(),
    });
    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/email/signup");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/email/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("---Response: ${response.statusCode} : ${response.body}");
      if (!context.mounted) return;

      if (response.statusCode == 200) {
        final decodedBody = json.decode(response.body);
        await storage.write(key: 'accessToken', value: decodedBody['accessToken']);
        await storage.write(
          key: 'expiresIn',
          value: DateTime.now()
              .add(Duration(seconds: decodedBody['expiresIn'] ?? 3600))
              .toIso8601String(),
        );
        await storage.write(key: 'refreshToken', value: decodedBody['refreshToken']);
        await storage.write(key: 'role', value: decodedBody['role'] ?? role);
        await storage.write(key: 'mobile', value: mobile);
        await storage.delete(key: 'userId');

        _showSnackBar(context: context, message: "Registration successful!", isSuccess: true);
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
        }
      } else {
        _showSnackBar(
          context: context,
          message: _friendlyError(response.statusCode,
              action: 'signup', serverMessage: _serverMessage(response.body)),
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint("---Error during email signup: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
  }

  // Get new access token using refresh token
  Future<int> getNewAccessToken({required BuildContext context}) async {
    String? refreshToken = await storage.read(key: 'refreshToken');
    if (refreshToken == null) {
      debugPrint("---No refresh token found");
      return 401;
    }

    if (!await isConnectedToInternet(context: context)) return 500;

    final Map<String, String> body = {"refreshToken": refreshToken};
    final jsonBody = json.encode(body);

    debugPrint("---Calling ${AppConstant.baseAdminUrl}/admin/auth/refresh");

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonBody,
          )
          .timeout(
            requestTimeoutDuration,
            onTimeout: () => http.Response(
              'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
              408,
            ),
          );

      debugPrint("---Response: ${response.statusCode}");
      debugPrint("---Response body: ${response.body}");

      if (response.statusCode == 200) {
        final decodedBody = json.decode(response.body);

        await storage.write(
          key: 'accessToken',
          value: decodedBody['accessToken'],
        );
        await storage.write(
          key: 'expiresIn',
          value: DateTime.now()
              .add(Duration(seconds: decodedBody['expiresIn'] ?? 3600))
              .toIso8601String(),
        );
        await storage.write(
          key: 'refreshToken',
          value: decodedBody['refreshToken'],
        );

        // Keep the foreground service's token current after a refresh
        await CallNotificationService.updateToken(
          decodedBody['accessToken'] ?? '',
        );

        // Token refresh is a silent, automatic operation — no user-facing
        // message.
      } else if (response.statusCode == 400 || response.statusCode == 401) {
        // Invalid refresh token, clear storage and redirect to login
        debugPrint("Invalid refresh token, logging out");
        await CallNotificationService.stop();
        await storage.deleteAll();
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            'login',
            (Route<dynamic> route) => false,
          );
        }
      }
      return response.statusCode;
    } catch (e) {
      debugPrint("---Error refreshing token: $e");
      return 500;
    }
  }

  // Logout user
  Future<void> logout({required BuildContext context}) async {
    try {
      // Stop the incoming-call foreground service
      await CallNotificationService.stop();

      // Invalidate refresh token on the backend
      final String? userId = await storage.read(key: "userId");
      if (userId != null) {
        try {
          await http
              .delete(
                Uri.parse(
                    '${AppConstant.baseAdminUrl}/admin/auth/logout/$userId'),
              )
              .timeout(requestTimeoutDuration);
        } catch (_) {
          // Best-effort — proceed with local logout even if server is unreachable
        }
      }

      // Clear all stored data
      await storage.deleteAll();

      debugPrint("---Logged out successfully");

      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Logged out successfully",
          isSuccess: true,
        );

        // Redirect to login
        Navigator.of(context, rootNavigator: true)
            .pushNamedAndRemoveUntil(
          'login',
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      debugPrint("---Error during logout: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Logout failed",
          isSuccess: false,
        );
      }
    }
  }

  // Helper method to show snackbar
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
      final decoded = jsonDecode(body);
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
        if (action == 'signin') return 'Phone number not registered. Please sign up first.';
        return 'Something went wrong. Please try again.';
      case 408:
        return 'Connection timed out. Please check your internet and try again.';
      case 409:
        if (action == 'signup') return 'This number is already registered. Please log in instead.';
        return 'A conflict occurred. Please try again.';
      case 500:
      case 502:
      case 503:
        return 'Server error. Please try again in a moment.';
      default:
        return serverMessage ?? 'Something went wrong. Please try again.';
    }
  }

  Future<int> requestUserId({required String accessToken}) async {
    final http.Response userIdResponse = await http
        .get(
          Uri.parse('${AppConstant.baseAdminUrl}/admin/user/get_id'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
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
      "auth apis for user id : ${userIdResponse.statusCode} ${userIdResponse.body}",
    );
    if (userIdResponse.statusCode == 200) {
      await storage.write(key: "userId", value: userIdResponse.body);
      // User id is now known — register the FCM device token so pushes arrive
      // even when the app is closed.
      unawaited(PushNotificationService.instance.registerToken());
    }
    return userIdResponse.statusCode;
  }

  Future<bool> isUserProfileCreated() async {
    String? userId = await storage.read(key: "userId");

    return userId != null ? true : false;
  }

  /// Current phone/email/loginMethod for the signed-in user — powers the
  /// "Login Method" settings screen.
  Future<Map<String, String>?> fetchMe({required BuildContext context}) async {
    final accessToken = await storage.read(key: 'accessToken');
    if (accessToken == null) return null;
    try {
      final response = await http.get(
        Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/me'),
        headers: {'Authorization': 'Bearer $accessToken'},
      ).timeout(requestTimeoutDuration);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k, (v ?? '').toString()));
      }
    } catch (e) {
      debugPrint("---Error fetching /me: $e");
    }
    return null;
  }

  /// Switches which OTP channel this account signs in with, after proving
  /// ownership of the target channel with a fresh OTP sent to it.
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
            Uri.parse('${AppConstant.baseAdminUrl}/admin/auth/change-login-method'),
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
      debugPrint("---Error changing login method: $e");
      if (context.mounted) {
        _showSnackBar(
          context: context,
          message: "Network error. Please check your internet and try again.",
          isSuccess: false,
        );
      }
    }
    return false;
  }
}
