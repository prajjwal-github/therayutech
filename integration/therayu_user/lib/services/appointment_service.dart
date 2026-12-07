import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/models/appointment/create_appointment_model.dart';
import 'package:therayu_user/services/api_client.dart';
import 'package:therayu_user/services/session_service.dart';
import 'package:therayu_user/utils/constants.dart';
import 'package:therayu_user/utils/exceptions.dart';
import 'package:http/http.dart' as http;

class AppointmentService {
  final String baseUserUrl = AppConstant.baseUserUrl;
  final FlutterSecureStorage storage = FlutterSecureStorage();
  final Duration requestTimeoutDuration = const Duration(seconds: 30);

  http.Response Function() get timeoutMessage => () {
    return http.Response(
      'Request timed out after ${requestTimeoutDuration.inSeconds} seconds',
      408,
    );
  };

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<int> getUserId() async {
    final raw = await storage.read(key: 'userId');
    var id = int.tryParse(raw ?? '');
    // Self-heal: the id may not be cached yet right after login/register/
    // profile-create or on a non-splash entry. Fetch + cache it once instead
    // of hard-failing (which showed an error until a manual refresh).
    if (id == null || id <= 0) id = await SessionService.instance.ensureUserId();
    if (id == null || id <= 0) throw Exception('User not authenticated');
    return id;
  }

  Future<Map<String, String>> headersWithToken() async {
    final expiresIn = await storage.read(key: 'expiresIn');
    if (expiresIn == null ||
        DateTime.tryParse(expiresIn)
                ?.isBefore(DateTime.now().add(const Duration(minutes: 1))) !=
            false) {
      throw const UnauthorizedException();
    }
    final token = await storage.read(key: "accessToken");
    return {...headers, 'Authorization': 'Bearer $token'};
  }

  Future<int> createAppointment({
    required int drId,
    required CreateAppointmentModel createAppointmentModel,
  }) async {
    try {
      final int userId = await getUserId();
      debugPrint(
        "Create Appointment request: ${createAppointmentModel.toMap()}",
      );
      final http.Response response = await ApiClient.instance.post(
        Uri.parse("$baseUserUrl/api/user/$userId/doctor/$drId/appointment"),
        body: jsonEncode(createAppointmentModel.toMap()),
      );
      debugPrint(
        "response from create appointment : ${response.statusCode} : ${response.body} ",
      );
      if (response.statusCode == 201) {
        final int? appointmentId = jsonDecode(response.body);
        if (appointmentId == null) {
          throw Exception("Appointment Creation Failed!");
        } else {
          return appointmentId;
        }
      } else if (response.statusCode == 401) {
        throw const UnauthorizedException();
      } else if (response.statusCode == 403) {
        throw Exception('You do not have permission to book this appointment.');
      } else if (response.statusCode == 409) {
        throw Exception('This time slot is already booked. Please choose another.');
      } else if (response.statusCode == 422) {
        throw Exception('Invalid appointment details. Please check and try again.');
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Pay-per-session recurring booking: books the SAME weekday/time for the
  /// next [weeks] weeks (weeks 2..N; the first is already booked). Each is a
  /// separate appointment the patient pays for as it occurs — no upfront
  /// charge here. Returns how many of the extra weeks were successfully booked
  /// (some may fail if that slot is unavailable).
  Future<int> createRecurringAppointments({
    required int drId,
    required CreateAppointmentModel first,
    required int weeks,
  }) async {
    int booked = 0;
    for (int i = 1; i < weeks; i++) {
      final offset = Duration(days: 7 * i);
      final model = first.copyWith(
        startTime: first.startTime.add(offset),
        appointmentDateTime: first.appointmentDateTime.add(offset),
      );
      try {
        await createAppointment(drId: drId, createAppointmentModel: model);
        booked++;
      } catch (_) {
        // Slot unavailable that week — skip it, keep going.
      }
    }
    return booked;
  }

  Future<List<Map<String, dynamic>>> getSchedule() async {
    try {
      final int userId = await getUserId();
      final http.Response response = await ApiClient.instance.get(
        Uri.parse("$baseUserUrl/api/user/$userId/schedule"),
      );

      debugPrint('Schedule response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load schedule: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> rescheduleAppointment(int appointmentId) async {
    try {
      final int userId = await getUserId();
      final http.Response response = await ApiClient.instance.patch(
        Uri.parse("$baseUserUrl/api/user/$userId/appointment/$appointmentId/reschedule"),
      );

      debugPrint('Reschedule appointment response: ${response.statusCode} ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to reschedule appointment: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> submitReview({
    required int appointmentId,
    required double rating,
    required String comment,
  }) async {
    try {
      final int userId = await getUserId();
      await ApiClient.instance.post(
        Uri.parse("$baseUserUrl/api/user/$userId/appointment/$appointmentId/review"),
        body: jsonEncode({'rating': rating, 'comment': comment}),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> cancelAppointment(int appointmentId, {String? reason}) async {
    try {
      final int userId = await getUserId();
      final base =
          "$baseUserUrl/api/user/$userId/appointment/$appointmentId/cancel";
      final uri = (reason != null && reason.trim().isNotEmpty)
          ? Uri.parse(base)
              .replace(queryParameters: {'reason': reason.trim()})
          : Uri.parse(base);
      final http.Response response = await ApiClient.instance.patch(uri);

      debugPrint('Cancel appointment response: ${response.statusCode} ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to cancel appointment: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
