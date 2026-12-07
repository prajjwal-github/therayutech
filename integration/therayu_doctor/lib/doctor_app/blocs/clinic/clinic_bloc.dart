import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_states.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:http/http.dart' as http;

class ClinicBloc extends Bloc<ClinicEvents, ClinicStates> {
  ClinicBloc() : super(ClinicInitial()) {
    on<SearchClinic>(_onSearchClinic);
    on<UploadClinic>(_onUploadClinic);
  }

  _onSearchClinic(SearchClinic event, Emitter<ClinicStates> emit) async {
    emit(ClinicLoading());
    try {
      http.Response response = await DoctorServices().getAffiliations(
        affiliationIdOrName: event.query,
      );
      debugPrint(
        "Search Clinic Response : ${response.statusCode} > ${response.body}",
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        emit(ClinicLoaded(data));
      } else {
        emit(ClinicError("Unable to get results"));
      }
    } catch (e) {
      debugPrint('Error searching clinics: $e');
      emit(ClinicError(e.toString()));
    }
  }

  _onUploadClinic(UploadClinic event, Emitter<ClinicStates> emit) async {
    debugPrint("Uploading clinic data : ${event.affiliation.toString()}");
    emit(ClinicLoading());
    try {
      http.Response response = await DoctorServices().createAffiliation(
        event.affiliation,
      );
      debugPrint(
        "Upload Clinic Response : ${response.statusCode} > ${response.body}",
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint("Clinic added successfully : ${response.body}");
        Map<String, dynamic> data = {};
        try {
          data = json.decode(response.body) as Map<String, dynamic>;
        } catch (e) {
          debugPrint('UploadClinic: JSON decode error: $e');
          emit(const ClinicError("Couldn't add clinic. Unexpected server response."));
          return;
        }
        emit(ClinicCreated(data));
      } else {
        String msg = "Couldn't add clinic. Please try again.";
        try {
          msg = jsonDecode(response.body)["message"] ?? msg;
        } catch (e) {
          debugPrint('UploadClinic: error body parse failed: $e');
        }
        emit(ClinicError(msg));
      }
    } catch (e) {
      debugPrint('Error uploading clinic: $e');
      emit(const ClinicError("Couldn't add clinic. Please try again."));
    }
  }
}
