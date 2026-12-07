import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/time_slot.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/schedule_timeslot_service.dart';
import 'schedule_online_events.dart';
import 'schedule_online_states.dart';

class ScheduleOnlineBloc
    extends Bloc<ScheduleOnlineEvent, ScheduleOnlineState> {
  final TimeslotRepository _repository;

  ScheduleOnlineBloc({TimeslotRepository? repository, AuthService? authService})
    : _repository = repository ?? TimeslotRepository(),
      super(const ScheduleOnlineInitial()) {
    on<FetchScheduleOnline>(_onFetchScheduleOnline);
    on<UploadScheduleOnline>(_onUploadScheduleOnline);
    on<FetchAllOnlineTimeSlots>(_onFetchAllOnlineTimeSlots);
  }

  /// Handle fetching existing schedule
  Future<void> _onFetchScheduleOnline(
    FetchScheduleOnline event,
    Emitter<ScheduleOnlineState> emit,
  ) async {
    emit(const FetchOnlineLoading());

    try {
      // Get authentication data
      final token = await AuthService.getToken();
      final doctorId = await AuthService.getDoctorId();

      // Validate authentication
      if (token == null || doctorId == null) {
        emit(
          const ScheduleOnlineError(
            message: 'Authentication required. Please login again.',
          ),
        );
        return;
      }

      // Call repository
      final response = await _repository.getAvailabilitySlot(
        doctorId: doctorId,
        token: token,
        availabilityId: event.availabilityId,
      );

      // Handle response
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final timeSlot = TimeSlot.fromJson(jsonData);
        emit(ScheduleOnlineLoaded(timeslotData: timeSlot));
      } else if (response.statusCode == 401) {
        emit(
          const ScheduleOnlineError(
            message: 'Session expired. Please login again.',
          ),
        );
      } else if (response.statusCode == 404) {
        emit(const ScheduleOnlineError(message: 'Schedule not found.'));
      } else {
        emit(
          const ScheduleOnlineError(
            message: "Couldn't load your schedule. Please try again.",
          ),
        );
      }
    } catch (e) {
      emit(const ScheduleOnlineError(message: 'Something went wrong. Please try again.'));
    }
  }

  /// Handle uploading/updating schedule
  Future<void> _onUploadScheduleOnline(
    UploadScheduleOnline event,
    Emitter<ScheduleOnlineState> emit,
  ) async {
    emit(const UploadOnlineLoading());

    try {
      // Validation
      final validationError = _validateInput(event);
      if (validationError != null) {
        emit(ScheduleOnlineError(message: validationError));
        return;
      }

      // Get authentication data
      final token = await AuthService.getToken();
      final doctorId = await AuthService.getDoctorId();

      // Validate authentication
      if (token == null || doctorId == null) {
        emit(
          const ScheduleOnlineError(
            message: 'Authentication required. Please login again.',
          ),
        );
        return;
      }

      // Prepare request body
      final requestBody = _prepareRequestBody(event);

      // Call repository - pure API call
      final response = await _repository.createOrUpdateSlots(
        doctorId: doctorId,
        token: token,
        requestBody: requestBody,
      );

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        // CR #5 — mirror the same hours to an in-person (offline) schedule at
        // the doctor's registered clinic when the "same schedule" toggle is on.
        final bool offlineAttempted =
            event.alsoOffline && event.offlineAddressId != null;
        bool offlineOk = true;
        if (offlineAttempted) {
          final offlineBody = {
            'mode': 'offline',
            'dayOfWeek': event.days,
            'offlineStartTime': _timeOfDayToString(event.startTime),
            'offlineEndTime': _timeOfDayToString(event.endTime),
            'offlineBreakDuration': event.breakDuration,
            'offlineSessionDuration': event.slotDuration,
            'offlineAddressId': event.offlineAddressId,
            if (event.fees != null) 'offlineConsultationFees': event.fees,
          };
          // Isolate the mirror write: its failure must NOT be reported as a
          // total failure, because the online schedule has already been saved.
          // Track its outcome so the UI can show an accurate partial status.
          try {
            final offlineResponse = await _repository.createOrUpdateSlots(
              doctorId: doctorId,
              token: token,
              requestBody: offlineBody,
            );
            offlineOk = offlineResponse.statusCode == 200 ||
                offlineResponse.statusCode == 201;
          } catch (e) {
            debugPrint('❌ In-person mirror save failed: $e');
            offlineOk = false;
          }
        }

        final String successMessage;
        if (!offlineAttempted) {
          successMessage = 'Schedule saved successfully!';
        } else if (offlineOk) {
          successMessage =
              'Saved for both online and in-person consultations!';
        } else {
          // Partial save — online is live, in-person didn't persist. Tell the
          // doctor exactly what to redo instead of a misleading "all good".
          successMessage =
              'Online schedule saved, but the in-person copy could not be '
              'saved. Please set your clinic (in-person) hours separately.';
        }
        emit(ScheduleOnlineUploadSuccess(
          message: successMessage,
          partial: offlineAttempted && !offlineOk,
        ));
      } else if (response.statusCode == 401) {
        emit(
          const ScheduleOnlineError(
            message: 'Session expired. Please login again.',
          ),
        );
      } else if (response.statusCode == 400) {
        // Parse error message from response
        String errorMessage = 'Please check the details and try again.';
        try {
          final errorBody = jsonDecode(response.body);
          errorMessage = errorBody['message'] ??
              errorBody['error'] ??
              'Please check the details and try again.';
        } catch (_) {}
        emit(ScheduleOnlineError(message: errorMessage));
      } else {
        emit(
          const ScheduleOnlineError(
            message: "Couldn't save your schedule. Please try again.",
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Exception in UploadScheduleOnline: $e');
      emit(const ScheduleOnlineError(message: 'Something went wrong. Please try again.'));
    }
  }

  /// Handle fetching all online time slots
  Future<void> _onFetchAllOnlineTimeSlots(
    FetchAllOnlineTimeSlots event,
    Emitter<ScheduleOnlineState> emit,
  ) async {
    emit(const FetchOnlineLoading());

    try {
      // Get authentication data
      final token = await AuthService.getToken();
      final doctorId = await AuthService.getDoctorId();

      // Validate authentication
      if (token == null || doctorId == null) {
        emit(
          const ScheduleOnlineError(
            message: 'Authentication required. Please login again.',
          ),
        );
        return;
      }

      // Call repository
      final response = await _repository.getAllAvailabilitySlots(
        doctorId: doctorId,
        token: token,
      );

      // Handle response
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        // Handle both list and single object responses
        List<TimeSlot> timeSlots = [];
        if (jsonData is List) {
          timeSlots = jsonData
              .map((item) => TimeSlot.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (jsonData is Map) {
          timeSlots = [TimeSlot.fromJson(jsonData as Map<String, dynamic>)];
        }

        emit(AllTimeSlotsLoaded(timeSlots: timeSlots));
      } else if (response.statusCode == 401) {
        emit(
          const ScheduleOnlineError(
            message: 'Session expired. Please login again.',
          ),
        );
      } else if (response.statusCode == 404) {
        // No time slots found yet, return empty list
        emit(const AllTimeSlotsLoaded(timeSlots: []));
      } else {
        emit(
          ScheduleOnlineError(
            message: "Couldn't load time slots. Please try again.",
          ),
        );
      }
    } catch (e) {
      emit(const ScheduleOnlineError(message: 'Something went wrong. Please try again.'));
    }
  }

  /// Validate input data
  String? _validateInput(UploadScheduleOnline event) {
    if (event.days.isEmpty) {
      return 'Please select at least one day';
    }

    if (event.slotDuration <= 0) {
      return 'Invalid slot duration';
    }

    if (event.breakDuration < 0) {
      return 'Invalid break duration';
    }

    // Validate time logic
    final startMinutes = event.startTime.hour * 60 + event.startTime.minute;
    final endMinutes = event.endTime.hour * 60 + event.endTime.minute;

    if (startMinutes >= endMinutes) {
      return 'End time must be after start time';
    }

    return null; // No errors
  }

  /// Prepare request body
  Map<String, dynamic> _prepareRequestBody(UploadScheduleOnline event) {
    final body = {
      'mode': 'online',
      'dayOfWeek': event.days,
      'onlineStartTime': _timeOfDayToString(event.startTime),
      'onlineEndTime': _timeOfDayToString(event.endTime),
      'onlineBreakDuration': event.breakDuration,
      'onlineSessionDuration': event.slotDuration,
    };

    // Include fees if provided
    if (event.fees != null) {
      body['onlineConsultationFees'] = event.fees!;
    }

    return body;
  }

  /// Convert TimeOfDay to API string format - Domain logic in BLoC
  String _timeOfDayToString(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }
}
