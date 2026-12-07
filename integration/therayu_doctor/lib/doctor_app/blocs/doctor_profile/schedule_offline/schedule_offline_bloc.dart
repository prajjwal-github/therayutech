import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/models/time_slot.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/schedule_timeslot_service.dart';
import 'schedule_offline_event.dart';
import 'schedule_offline_state.dart';

class ScheduleOfflineBloc
    extends Bloc<ScheduleOfflineEvent, ScheduleOfflineState> {
  final TimeslotRepository _repository;

  // Cache clinics to maintain across state changes
  List<ClinicAddress>? _cachedClinics;

  ScheduleOfflineBloc({
    TimeslotRepository? repository,
    AuthService? authService,
  }) : _repository = repository ?? TimeslotRepository(),
       super(const ScheduleOfflineInitial()) {
    on<FetchClinicAddresses>(_onFetchClinicAddresses);
    on<FetchScheduleOffline>(_onFetchScheduleOffline);
    on<UploadScheduleOffline>(_onUploadScheduleOffline);
  }

  /// Handle fetching clinic addresses
  Future<void> _onFetchClinicAddresses(
    FetchClinicAddresses event,
    Emitter<ScheduleOfflineState> emit,
  ) async {
    emit(const ClinicsLoading());

    // cashed the clinics if already got from doctor profile endpoint
    if (event.preloadedClinics != null && event.preloadedClinics!.isNotEmpty) {
      _cachedClinics = event.preloadedClinics;
      emit(ClinicsLoaded(clinics: event.preloadedClinics!));
      return;
    }

    // if cashed clinics not available then call the api
    try {
      // Get authentication data
      final token = await AuthService.getToken();
      final doctorId = await AuthService.getDoctorId();

      // Validate authentication
      if (token == null || doctorId == null) {
        emit(
          const ScheduleOfflineError(
            message: 'Authentication required. Please login again.',
          ),
        );
        return;
      }

      // Call repository
      final response = await _repository.getDoctorClinics(
        doctorId: doctorId,
        token: token,
      );

      // Handle response
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);

        // Parse clinics - BLoC responsibility
        final clinics = _parseClinics(jsonList);
        _cachedClinics = clinics;

        if (clinics.isEmpty) {
          emit(
            const ScheduleOfflineError(
              message: 'No clinic addresses found. Please add a clinic first.',
            ),
          );
        } else {
          emit(ClinicsLoaded(clinics: clinics));
        }
      } else if (response.statusCode == 401) {
        emit(
          const ScheduleOfflineError(
            message: 'Session expired. Please login again.',
          ),
        );
      } else if (response.statusCode == 404) {
        emit(
          const ScheduleOfflineError(
            message: 'No clinics found. Please add a clinic first.',
          ),
        );
      } else {
        emit(
          ScheduleOfflineError(
            message: "Couldn't load clinics. Please try again.",
          ),
        );
      }
    } catch (e) {
      debugPrint('Exception in FetchClinicAddresses: $e');
      emit(const ScheduleOfflineError(message: 'Something went wrong. Please try again.'));
    }
  }

  /// Handle fetching existing schedule
  Future<void> _onFetchScheduleOffline(
    FetchScheduleOffline event,
    Emitter<ScheduleOfflineState> emit,
  ) async {
    emit(const FetchOfflineLoading());

    try {
      // Get authentication data
      final token = await AuthService.getToken();
      final doctorId = await AuthService.getDoctorId();

      // Validate authentication
      if (token == null || doctorId == null) {
        emit(
          ScheduleOfflineError(
            message: 'Authentication required. Please login again.',
            clinics: _cachedClinics,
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
        emit(
          ScheduleOfflineLoaded(
            timeslotData: timeSlot,
            clinics: _cachedClinics,
          ),
        );
      } else if (response.statusCode == 401) {
        emit(
          ScheduleOfflineError(
            message: 'Session expired. Please login again.',
            clinics: _cachedClinics,
          ),
        );
      } else if (response.statusCode == 404) {
        emit(
          ScheduleOfflineError(
            message: 'Schedule not found.',
            clinics: _cachedClinics,
          ),
        );
      } else {
        emit(
          ScheduleOfflineError(
            message: "Couldn't load your schedule. Please try again.",
            clinics: _cachedClinics,
          ),
        );
      }
    } catch (e) {
      emit(
        ScheduleOfflineError(
          message: 'Something went wrong. Please try again.',
          clinics: _cachedClinics,
        ),
      );
    }
  }

  /// Handle uploading/updating schedule
  Future<void> _onUploadScheduleOffline(
    UploadScheduleOffline event,
    Emitter<ScheduleOfflineState> emit,
  ) async {
    emit(const UploadOfflineLoading());

    try {
      // Validation
      final validationError = _validateInput(event);
      if (validationError != null) {
        debugPrint('❌ Validation failed: $validationError');
        emit(
          ScheduleOfflineError(
            message: validationError,
            clinics: _cachedClinics,
          ),
        );
        return;
      }

      // Get authentication data
      final token = await AuthService.getToken();
      final doctorId = await AuthService.getDoctorId();

      // ✅ DEBUG
      debugPrint(
        '🔐 Auth Data - Token: ${token?.substring(0, 20)}..., DoctorId: $doctorId',
      );

      // Validate authentication
      if (token == null || doctorId == null) {
        emit(
          ScheduleOfflineError(
            message: 'Authentication required. Please login again.',
            clinics: _cachedClinics,
          ),
        );
        return;
      }

      // Prepare request body - BLoC responsibility
      final requestBody = _prepareRequestBody(event);

      // ✅ DEBUG: Print request body
      debugPrint('📤 Sending request to API:');
      debugPrint('URL: /api/doctor/$doctorId/availability');
      debugPrint('Body: ${jsonEncode(requestBody)}');

      // Call repository - pure API call
      final response = await _repository.createOrUpdateSlots(
        doctorId: doctorId,
        token: token,
        requestBody: requestBody,
      );

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Schedule saved successfully');
        emit(
          ScheduleOfflineUploadSuccess(
            message: 'Schedule saved successfully!',
            clinics: _cachedClinics,
          ),
        );
      } else if (response.statusCode == 401) {
        emit(
          ScheduleOfflineError(
            message: 'Session expired. Please login again.',
            clinics: _cachedClinics,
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
        } catch (e) {
          debugPrint('ScheduleOffline: error body parse failed: $e');
        }
        emit(
          ScheduleOfflineError(message: errorMessage, clinics: _cachedClinics),
        );
      } else {
        emit(
          ScheduleOfflineError(
            message: "Couldn't save your schedule. Please try again.",
            clinics: _cachedClinics,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Exception in UploadScheduleOffline: $e');
      emit(
        ScheduleOfflineError(
          message: 'Something went wrong. Please try again.',
          clinics: _cachedClinics,
        ),
      );
    }
  }

  /// Parse clinic data
  List<ClinicAddress> _parseClinics(List<dynamic> jsonList) {
    return jsonList.map((json) {
      final addressLine1 = json['addressLine1'] ?? '';
      final addressLine2 = json['addressLine2'] ?? '';
      final city = json['city'] ?? '';
      final district = json['district'] ?? '';
      final state = json['state'] ?? '';
      final pinCode = json['pinCode'] ?? '';

      // Build full address
      final parts = [
        addressLine1,
        if (addressLine2.isNotEmpty) addressLine2,
        city,
        if (district.isNotEmpty) district,
        state,
        if (pinCode.isNotEmpty) pinCode,
      ].where((part) => part.isNotEmpty);

      final fullAddress = parts.join(', ');

      return ClinicAddress(
        id: json['addressId'] ?? 0,
        name: json['clinicName'] ?? 'Unknown Clinic',
        fullAddress: fullAddress,
      );
    }).toList();
  }

  /// Validate input data
  String? _validateInput(UploadScheduleOffline event) {
    if (event.days.isEmpty) {
      return 'Please select at least one day';
    }

    if (event.slotDuration <= 0) {
      return 'Invalid slot duration';
    }

    if (event.breakDuration < 0) {
      return 'Invalid break duration';
    }

    if (event.fees <= 0) {
      return 'Please enter valid consultation fees';
    }

    if (event.addressId <= 0) {
      return 'Please select a clinic address';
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
  Map<String, dynamic> _prepareRequestBody(UploadScheduleOffline event) {
    return {
      'mode': 'offline',
      'dayOfWeek': event.days,
      'offlineStartTime': _timeOfDayToString(event.startTime),
      'offlineEndTime': _timeOfDayToString(event.endTime),
      'offlineBreakDuration': event.breakDuration,
      'offlineSessionDuration': event.slotDuration,
      'offlineAddressId': event.addressId,
      'offlineConsultationFees': event.fees,
    };
  }

  /// Convert TimeOfDay to API string format
  String _timeOfDayToString(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }
}
