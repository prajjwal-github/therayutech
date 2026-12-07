import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/auth/auth_apis.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_state.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:http/http.dart' as http;

class UpdateDoctorProfileBloc
    extends Bloc<UpdateDoctorProfileEvent, UpdateDoctorProfileState> {
  final DoctorServices _services;
  final AuthApis _authApis;

  final int _initialStep;

  UpdateDoctorProfileBloc(
      {DoctorServices? doctorServices, AuthApis? authApis, int initialStep = 0})
    : _services = doctorServices ?? DoctorServices(),
      _authApis = authApis ?? AuthApis(),
      _initialStep = initialStep,
      // Start in Loading so the saved profile can be fetched and seeded before
      // the step form's initState reads its values (otherwise editing shows a
      // blank form because the reused State never re-reads).
      super(UpdateDoctorProfileLoading()) {
    on<LoadExistingProfile>(_onLoadExistingProfile);
    on<UpdatePersonalDetails>(_onUpdatePersonalDetails);
    on<UpdateProfessionalDetails>(_onUpdateProfessionalDetails);
    on<UpdateClinicsDetails>(_onUpdateClinicsDetails);
    on<UpdateRegistrationDetails>(_onUpdateRegistrationDetails);
    on<UpdatePaymentAndBankDetails>(_onUpdatePaymentAndBankDetails);
    on<GoToStep>(_onGoToStep);
    on<SendDataToServer>(_onSendDataToServer);
    add(const LoadExistingProfile());
  }

  Future<void> _onLoadExistingProfile(
    LoadExistingProfile event,
    Emitter<UpdateDoctorProfileState> emit,
  ) async {
    UpdateDoctorProfileData seeded = UpdateDoctorProfileData();
    try {
      final p = await _services.getDoctorProfile();
      // Map the saved profile onto the editable form (affiliations are handled
      // by step 3's own clinic search; dob isn't returned so it stays blank).
      seeded = UpdateDoctorProfileData(
        firstName: p.firstName,
        middleName: p.middleName,
        lastName: p.lastName,
        dob: p.dob,
        gender: p.gender,
        about: p.about,
        speciality: p.specialisation,
        qualification: p.qualification,
        college: p.college,
        experience: p.experience?.toString(),
        registrationNumber: p.registrationNumber,
        registrationCouncil: p.registrationCouncil,
        registrationYear: p.registrationYear,
        panCardNumber: p.panCardNumber,
        accountHolder: p.accountHolder,
        accountNumber: p.accountNumber,
        ifsc: p.ifsc,
        affiliations: _affiliationsFromAddress(p.address),
      );
    } catch (e) {
      debugPrint('LoadExistingProfile (new doctor / offline): $e');
    }
    emit(UpdateDoctorProfileLoaded(stepIndex: _initialStep, data: seeded));
  }

  /// Build the saved clinics (with their affiliation ids) from the profile's
  /// `address` list so step 3 pre-selects them on edit.
  List<Affiliation>? _affiliationsFromAddress(List<dynamic>? address) {
    if (address == null) return null;
    final list = <Affiliation>[];
    for (final c in address) {
      if (c is Map && c['id'] is int) {
        list.add(Affiliation(
          id: c['id'] as int,
          name: (c['clinicName'] ?? c['name'] ?? '').toString(),
          city: (c['city'] ?? '').toString(),
        ));
      }
    }
    return list.isEmpty ? null : list;
  }

  void _onUpdatePersonalDetails(
    UpdatePersonalDetails event,
    Emitter<UpdateDoctorProfileState> emit,
  ) {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      final updatedData = currentState.data.copyWith(data: event.data);
      emit(
        UpdateDoctorProfileLoaded(
          stepIndex: currentState.stepIndex,
          data: updatedData,
        ),
      );
    }
  }

  void _onUpdateProfessionalDetails(
    UpdateProfessionalDetails event,
    Emitter<UpdateDoctorProfileState> emit,
  ) {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      final updatedData = currentState.data.copyWith(data: event.data);
      emit(
        UpdateDoctorProfileLoaded(
          stepIndex: currentState.stepIndex,
          data: updatedData,
        ),
      );
    }
  }

  void _onUpdateClinicsDetails(
    UpdateClinicsDetails event,
    Emitter<UpdateDoctorProfileState> emit,
  ) {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      final updatedData = currentState.data.copyWith(data: event.data);
      emit(
        UpdateDoctorProfileLoaded(
          stepIndex: currentState.stepIndex,
          data: updatedData,
        ),
      );
    }
  }

  void _onUpdateRegistrationDetails(
    UpdateRegistrationDetails event,
    Emitter<UpdateDoctorProfileState> emit,
  ) {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      final updatedData = currentState.data.copyWith(data: event.data);
      emit(
        UpdateDoctorProfileLoaded(
          stepIndex: currentState.stepIndex,
          data: updatedData,
        ),
      );
    }
  }

  FutureOr<void> _onUpdatePaymentAndBankDetails(
    UpdatePaymentAndBankDetails event,
    Emitter<UpdateDoctorProfileState> emit,
  ) {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      final updatedData = currentState.data.copyWith(data: event.data);
      emit(
        UpdateDoctorProfileLoaded(
          stepIndex: currentState.stepIndex,
          data: updatedData,
        ),
      );
    }
  }

  void _onGoToStep(GoToStep event, Emitter<UpdateDoctorProfileState> emit) {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      emit(currentState.copyWith(stepIndex: event.stepIndex));
    }
  }

  FutureOr<void> _onSendDataToServer(
    SendDataToServer event,
    Emitter<UpdateDoctorProfileState> emit,
  ) async {
    if (state is UpdateDoctorProfileLoaded) {
      final currentState = state as UpdateDoctorProfileLoaded;
      emit(UpdateDoctorProfileLoading());
      try {
        http.Response response = await _services.saveDoctorProfile(
          currentState.data,
        );

        debugPrint("${response.statusCode} : ${response.body.toString()}");
        if (response.statusCode >= 200 && response.statusCode < 300) {
          // Fetch and store doctorId so the home screen can use it
          final idStatus = await _authApis.requestDoctorId();
          debugPrint("requestDoctorId after save: $idStatus");
          // Navigation is handled by the outer widget via BlocListener
          emit(const UpdateDoctorProfileSaved());
        } else {
          String msg = "Couldn't save profile. Please try again.";
          try {
            final body = jsonDecode(response.body);
            msg = body['message'] ?? msg;
          } catch (e) {
            debugPrint('Could not parse profile save error body: $e');
          }
          emit(UpdateDoctorProfileError(message: msg));
          emit(currentState);
        }
      } catch (e) {
        debugPrint('Error saving doctor profile: $e');
        emit(const UpdateDoctorProfileError(message: "Couldn't save profile. Please try again."));
        emit(currentState);
      }
    }
  }
}
