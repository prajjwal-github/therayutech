import 'dart:convert';

import 'package:therayu_doctor/doctor_app/models/subscription_status.dart';
import 'package:therayu_doctor/services/api_client.dart';
import 'package:therayu_doctor/utils/constants.dart';

/// Talks to the doctor-module subscription endpoints
/// (DoctorSubscriptionController) — status, checkout, verify, cancel.
class SubscriptionService {
  static String _baseUrl(int doctorId) => "$doctorServerIP/api/doctor/$doctorId/subscription";

  Future<SubscriptionStatus> getStatus(int doctorId) async {
    final res = await ApiClient.instance.get(Uri.parse(_baseUrl(doctorId)));
    if (res.statusCode != 200) {
      throw Exception('Failed to load subscription status (${res.statusCode})');
    }
    return SubscriptionStatus.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<SubscriptionCheckout> createCheckout(int doctorId) async {
    final res = await ApiClient.instance.post(Uri.parse('${_baseUrl(doctorId)}/checkout'));
    if (res.statusCode != 200) {
      String msg = 'Could not start checkout';
      try {
        msg = (jsonDecode(res.body) as Map)['message']?.toString() ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }
    return SubscriptionCheckout.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<SubscriptionStatus> verify({
    required int doctorId,
    required String paymentId,
    required String subscriptionId,
    required String signature,
  }) async {
    final res = await ApiClient.instance.post(
      Uri.parse('${_baseUrl(doctorId)}/verify'),
      body: jsonEncode({
        'razorpayPaymentId': paymentId,
        'razorpaySubscriptionId': subscriptionId,
        'razorpaySignature': signature,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Payment verification failed (${res.statusCode})');
    }
    return SubscriptionStatus.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> cancel(int doctorId) async {
    final res = await ApiClient.instance.post(Uri.parse('${_baseUrl(doctorId)}/cancel'));
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Could not cancel subscription (${res.statusCode})');
    }
  }
}
