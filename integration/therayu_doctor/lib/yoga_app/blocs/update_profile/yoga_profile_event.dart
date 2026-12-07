import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/yoga_app/models/yoga_profile_data.dart';

abstract class YogaProfileEvent extends Equatable {
  const YogaProfileEvent();

  @override
  List<Object?> get props => [];
}

class UpdatePersonalDetails extends YogaProfileEvent {
  final YogaProfileData data;
  const UpdatePersonalDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdateProfessionalDetails extends YogaProfileEvent {
  final YogaProfileData data;
  const UpdateProfessionalDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdateVerificationDetails extends YogaProfileEvent {
  final YogaProfileData data;
  const UpdateVerificationDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class UpdatePaymentDetails extends YogaProfileEvent {
  final YogaProfileData data;
  const UpdatePaymentDetails(this.data);

  @override
  List<Object?> get props => [data];
}

class GoToStep extends YogaProfileEvent {
  final int stepIndex;
  const GoToStep(this.stepIndex);

  @override
  List<Object?> get props => [stepIndex];
}

class SendDataToServer extends YogaProfileEvent {
  final YogaProfileData? data;
  final BuildContext context;
  const SendDataToServer({this.data, required this.context});
}
