import 'package:flutter/foundation.dart';
import 'package:sendotp_flutter_sdk/sendotp_flutter_sdk.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// Outcome of an OTP operation: either a token (verification) or a message
/// that can be shown to the user as-is.
class OtpResult {
  final String? token;
  final String? error;

  const OtpResult.success([this.token]) : error = null;
  const OtpResult.failure(this.error) : token = null;

  bool get ok => error == null;
}

/// Sends and verifies OTPs through the MSG91 OTP widget.
///
/// MSG91 owns the whole code lifecycle — it generates, delivers, expires and
/// checks the OTP — and hands back a signed access token once the user has
/// proved the number. That token, not the six digits, is what goes to our
/// backend, which re-checks it with MSG91 before issuing a Therayu JWT. The app
/// is therefore never trusted to assert "this number is verified".
///
/// Sending goes out on MSG91's own DLT-registered template, which is why no
/// TRAI registration is needed on our side.
///
/// While [AppConstant.useMsg91Widget] is false every method is inert and the
/// app keeps posting the typed six digits, matching a backend still running in
/// mock or server-side OTP mode. Both sides must be switched together.
class Msg91OtpService {
  Msg91OtpService._();

  static bool get enabled => AppConstant.useMsg91Widget;

  /// Identifies the current OTP exchange to MSG91; set by [send], consumed by
  /// [verify] and [resend].
  static String? _reqId;

  /// Call once during app start-up, before any OTP screen is reachable.
  static void init() {
    if (!enabled) {
      // `enabled` is a compile-time const, so this line is also the quickest
      // way to tell whether a running build predates a flag change — a hot
      // reload will not pick one up.
      debugPrint('OTP: development mode — no SMS is sent, backend expects its '
          'own dev code. Set AppConstant.useMsg91Widget to enable MSG91.');
      return;
    }
    debugPrint('OTP: MSG91 widget enabled — the backend must also run with '
        'OTP_PROVIDER=msg91-widget or logins will be rejected.');
    OTPWidget.initializeWidget(
      AppConstant.msg91WidgetId,
      AppConstant.msg91TokenAuth,
    );
  }

  /// Asks MSG91 to deliver a code to [mobile].
  static Future<OtpResult> send(String mobile) async {
    if (!enabled) return const OtpResult.success();
    try {
      final response = await OTPWidget.sendOTP({
        'identifier': _withCountryCode(mobile),
      });
      if (response == null) {
        return const OtpResult.failure(
            'OTP service is not configured. Please contact support.');
      }
      if (!_isSuccess(response)) {
        return OtpResult.failure(_readableError(response));
      }
      _reqId = _payload(response);
      return const OtpResult.success();
    } catch (e) {
      debugPrint('MSG91 sendOTP failed: $e');
      return const OtpResult.failure(
          "Couldn't send the OTP. Please check your connection and try again.");
    }
  }

  /// Re-sends the current code; [voice] switches to a call, which is the usual
  /// fallback when SMS is not arriving on a particular network.
  static Future<OtpResult> resend({bool voice = false}) async {
    if (!enabled) return const OtpResult.success();
    final reqId = _reqId;
    if (reqId == null) {
      return const OtpResult.failure('Please request a new OTP.');
    }
    try {
      final response = await OTPWidget.retryOTP({
        'reqId': reqId,
        'retryChannel': voice ? 4 : 11,
      });
      if (response == null || !_isSuccess(response)) {
        return OtpResult.failure(
            response == null ? "Couldn't resend the OTP." : _readableError(response));
      }
      return const OtpResult.success();
    } catch (e) {
      debugPrint('MSG91 retryOTP failed: $e');
      return const OtpResult.failure("Couldn't resend the OTP. Please try again.");
    }
  }

  /// Exchanges the digits the user typed for MSG91's signed access token.
  ///
  /// The returned token is what the backend verifies; a wrong or expired code
  /// comes back as a failure with a message worth showing.
  static Future<OtpResult> verify(String otp) async {
    if (!enabled) return OtpResult.success(otp);
    final reqId = _reqId;
    if (reqId == null) {
      return const OtpResult.failure('Please request a new OTP.');
    }
    try {
      final response = await OTPWidget.verifyOTP({'reqId': reqId, 'otp': otp});
      if (response == null) {
        return const OtpResult.failure('OTP service is not configured.');
      }
      if (!_isSuccess(response)) {
        return OtpResult.failure(_readableError(response));
      }
      final token = _payload(response);
      if (token == null || token.isEmpty) {
        return const OtpResult.failure(
            'Could not confirm the OTP. Please try again.');
      }
      return OtpResult.success(token);
    } catch (e) {
      debugPrint('MSG91 verifyOTP failed: $e');
      return const OtpResult.failure(
          'That OTP could not be verified. Please re-enter it.');
    }
  }

  /// Drops the current exchange, so a stale reqId is never reused for a
  /// different number.
  static void reset() => _reqId = null;

  static bool _isSuccess(Map<String, dynamic> r) =>
      (r['type'] ?? '').toString().toLowerCase() == 'success';

  /// MSG91 returns the useful value — reqId on send, token on verify — in
  /// `message`.
  static String? _payload(Map<String, dynamic> r) => r['message']?.toString();

  /// MSG91's error text is user-facing enough to show ("OTP not match",
  /// "OTP expired"), but fall back to something generic if it is missing.
  static String _readableError(Map<String, dynamic> r) {
    final message = r['message']?.toString();
    if (message == null || message.isEmpty) {
      return 'That OTP is not valid. Please try again.';
    }
    return message;
  }

  /// MSG91 wants country code + number with no plus sign; the app collects
  /// bare ten-digit Indian numbers.
  static String _withCountryCode(String mobile) {
    final digits = mobile.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 ? '${AppConstant.msg91CountryCode}$digits' : digits;
  }
}
