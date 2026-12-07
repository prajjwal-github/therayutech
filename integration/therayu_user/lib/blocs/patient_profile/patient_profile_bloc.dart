import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:http/http.dart' as http;
import 'package:therayu_user/blocs/patient_profile/patient_profile_event.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_state.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/user_service.dart';
import 'package:therayu_user/utils/constants.dart';

class PatientProfileBloc
    extends Bloc<PatientProfileEvent, PatientProfileState> {

  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  PatientProfileBloc()
    : super(const PatientProfileLoaded(stepIndex: 0, data: UserProfileData())) {
    // Register event handlers
    on<UpdatePersonalInfo>(_onUpdatePersonalInfo);
    on<UpdateContactInfo>(_onUpdateContactInfo);
    on<UpdateMedicalInfo>(_onUpdateMedicalInfo);
    on<GoToStep>(_onGoToStep);
    on<SubmitProfile>(_onSubmitProfile);
  }

  // Generic method to handle state updates with error handling
  void _safeUpdateState<T extends PatientProfileEvent>(
    T event,
    Emitter<PatientProfileState> emit,
    UserProfileData Function(UserProfileData) updateFunction,
    String errorMessage,
  ) {
    final currentState = state;
    if (currentState is! PatientProfileLoaded) return;

    try {
      final updatedData = updateFunction(currentState.data);
      emit(currentState.copyWith(data: updatedData));
    } catch (e) {
      emit(PatientProfileError(message: '$errorMessage: $e'));
      // Restore previous state after showing error
      emit(currentState);
    }
  }

  /// Best-effort upload of the registration photo after the profile exists.
  /// Swallows errors so a failed photo upload never blocks account creation.
  Future<void> _uploadRegistrationPhoto(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;
    try {
      final rawId = await _storage.read(key: 'userId');
      final userId = int.tryParse(rawId ?? '');
      if (userId == null || userId <= 0) return;
      await UserService().uploadProfilePic(userId, XFile(imagePath));
    } catch (e) {
      debugPrint('Registration photo upload failed (non-fatal): $e');
    }
  }

  Future<void> _fetchAndStoreUserId() async {
    try {
      final token = await _storage.read(key: 'accessToken') ?? '';
      final response = await http
          .get(
            Uri.parse('${AppConstant.baseAdminUrl}/admin/user/get_id'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        await _storage.write(key: 'userId', value: response.body);
      }
    } catch (_) {
      // Best-effort; home screen will handle the missing userId gracefully
    }
  }

  // Step 1: Personal Information
  void _onUpdatePersonalInfo(
    UpdatePersonalInfo event,
    Emitter<PatientProfileState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        firstName: event.personalData.firstName,
        middleName: event.personalData.middleName,
        lastName: event.personalData.lastName,
        dob: event.personalData.dob,
        gender: event.personalData.gender,
        occupation: event.personalData.occupation,
        localImagePath: event.personalData.localImagePath,
      ),
      'Failed to update personal information',
    );
  }

  // Step 2: Contact Information
  void _onUpdateContactInfo(
    UpdateContactInfo event,
    Emitter<PatientProfileState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        addressLine1: event.contactData.addressLine1,
        addressLine2: event.contactData.addressLine2,
        cityId: event.contactData.cityId,
      ),
      'Failed to update contact information',
    );
  }

  // Step 3: Medical Background
  void _onUpdateMedicalInfo(
    UpdateMedicalInfo event,
    Emitter<PatientProfileState> emit,
  ) {
    _safeUpdateState(
      event,
      emit,
      (data) => data.copyWith(
        bloodGroup: event.medicalData.bloodGroup,
        heightCm: event.medicalData.heightCm,
        weightKg: event.medicalData.weightKg,
        bmi: event.medicalData.bmi,
        currentMedication: event.medicalData.currentMedication,
        pastSurgeries: event.medicalData.pastSurgeries,
      ),
      'Failed to update medical information',
    );
  }

  // Navigation
  void _onGoToStep(GoToStep event, Emitter<PatientProfileState> emit) {
    final currentState = state;
    if (currentState is! PatientProfileLoaded) return;

    try {
      if (event.stepIndex < 0 || event.stepIndex > 2) {
        emit(
          PatientProfileError(
            message: 'Invalid step index: ${event.stepIndex}',
          ),
        );
        emit(currentState);
        return;
      }

      emit(currentState.copyWith(stepIndex: event.stepIndex));
    } catch (e) {
      emit(PatientProfileError(message: 'Failed to navigate to step: $e'));
      emit(currentState);
    }
  }

  // submit profile

  Future<void> _onSubmitProfile(
    SubmitProfile event,
    Emitter<PatientProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PatientProfileLoaded) return;

    try {
      emit(PatientProfileLoading());

      final data = currentState.data;

      // Submit to backend API
      final response = await _apiService.createPatientProfile(data);

      if (response.statusCode == 201) {
        debugPrint("got response as 201: ${response.body}");
        await _fetchAndStoreUserId();
        // The photo picked during registration isn't part of the create-profile
        // payload — upload it now (best-effort) so it shows on home immediately
        // instead of never appearing. Failure here shouldn't block onboarding.
        await _uploadRegistrationPhoto(data.localImagePath);
        emit(const PatientProfileSubmitted(data: 'success'));
      } else {
        debugPrint('---Profile submit failed: ${response.statusCode} ${response.body}');
        emit(PatientProfileError(message: 'Server error ${response.statusCode}: ${response.body}'));
        emit(currentState);
      }
    } on ApiException catch (e) {
      // Handle API-specific errors
      emit(PatientProfileError(message: e.message));

      // Restore previous state
      emit(currentState);
    } catch (e) {
      debugPrint('---Profile submission unexpected error: ${e.runtimeType}: $e');
      emit(PatientProfileError(message: 'Error: ${e.toString()}'));
      emit(currentState);

      // Log error for debugging
      debugPrint('---Profile submission error: $e');
    }
  }
}
