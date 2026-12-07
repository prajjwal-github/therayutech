import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/services/instructor_services.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_event.dart';
import 'package:therayu_doctor/yoga_app/blocs/update_profile/yoga_profile_state.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';
import 'package:http/http.dart' as http;

class YogaProfileBloc extends Bloc<YogaProfileEvent, YogaProfileState> {
  YogaProfileBloc()
    : super(YogaProfileLoaded(stepIndex: 0, data: YogaProfileData())) {
    on<UpdatePersonalDetails>(_onUpdatePersonalDetails);
    on<UpdateProfessionalDetails>(_onUpdateProfessionalDetails);
    on<UpdateVerificationDetails>(_onUpdateVerificationDetails);
    on<UpdatePaymentDetails>(_onUpdatePaymentDetails);
    on<GoToStep>(_onGoToStep);
    on<SendDataToServer>(_onSendDataToServer);
  }

  void _onUpdatePersonalDetails(
    UpdatePersonalDetails event,
    Emitter<YogaProfileState> emit,
  ) {
    if (state is YogaProfileLoaded) {
      final currentState = state as YogaProfileLoaded;
      final updatedDate = currentState.data.copyWith(data: event.data);
      emit(
        YogaProfileLoaded(stepIndex: currentState.stepIndex, data: updatedDate),
      );
    }
  }

  void _onUpdateProfessionalDetails(
    UpdateProfessionalDetails event,
    Emitter<YogaProfileState> emit,
  ) {
    if (state is YogaProfileLoaded) {
      final currentState = state as YogaProfileLoaded;
      final updatedDate = currentState.data.copyWith(data: event.data);
      emit(
        YogaProfileLoaded(stepIndex: currentState.stepIndex, data: updatedDate),
      );
    }
  }

  void _onUpdateVerificationDetails(
    UpdateVerificationDetails event,
    Emitter<YogaProfileState> emit,
  ) {
    if (state is YogaProfileLoaded) {
      final currentState = state as YogaProfileLoaded;
      final updatedDate = currentState.data.copyWith(data: event.data);
      emit(
        YogaProfileLoaded(stepIndex: currentState.stepIndex, data: updatedDate),
      );
    }
  }

  void _onUpdatePaymentDetails(
    UpdatePaymentDetails event,
    Emitter<YogaProfileState> emit,
  ) {
    if (state is YogaProfileLoaded) {
      final currentState = state as YogaProfileLoaded;
      final updatedDate = currentState.data.copyWith(data: event.data);
      emit(
        YogaProfileLoaded(stepIndex: currentState.stepIndex, data: updatedDate),
      );
    }
  }

  void _onGoToStep(GoToStep event, Emitter<YogaProfileState> emit) {
    if (state is YogaProfileLoaded) {
      final currentState = state as YogaProfileLoaded;
      emit(currentState.copyWith(stepIndex: event.stepIndex));
    }
  }

  FutureOr<void> _onSendDataToServer(
    SendDataToServer event,
    Emitter<YogaProfileState> emit,
  ) async {
    if (state is YogaProfileLoaded) {
      final currentState = state as YogaProfileLoaded;
      debugPrint("sending data to server");
      http.Response response = await InstructorServices().saveInstructorProfile(
        currentState.data,
      );
      debugPrint(
        "response from server : ${response.statusCode} , ${response.body}",
      );
      if (response.statusCode == 200) {
        event.context.mounted
            ? Navigator.pushNamedAndRemoveUntil(
                event.context,
                'yoga_home',
                (Route<dynamic> route) => false,
              )
            : debugPrint(
                "context.mounted is false, not redirecting to yoga_dashboard",
              );
      } else {
        debugPrint("Error occured : ${response.statusCode} = ${response.body}");
      }
    }
  }
}
